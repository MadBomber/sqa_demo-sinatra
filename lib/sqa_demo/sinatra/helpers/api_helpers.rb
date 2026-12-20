# frozen_string_literal: true

require_relative '../support/ohlcv'
require_relative '../support/stock_payload'
require_relative '../support/indicator_series'
require_relative '../support/candlestick_scanner'
require_relative '../support/fpop_forecast'
require_relative '../support/price_math'

module SqaDemo
  module Sinatra
    module Helpers
      module ApiHelpers
        BACKTEST_SETTINGS = { initial_capital: 10_000.0, commission: 1.0 }.freeze

        # GET /api/stock/:ticker - basic OHLCV stats filtered by period
        def api_stock_response(ticker_param, period = 'all')
          with_api_errors do
            ticker = ticker_param.upcase
            ohlcv = extract_ohlcv(SQA::Stock.new(ticker: ticker))

            StockPayload.new(ticker: ticker, period: period, ohlcv: ohlcv).to_h.to_json
          end
        end

        # GET /api/indicators/:ticker - technical indicators + candlestick patterns filtered by period
        def api_indicators_response(ticker_param, period = 'all')
          with_api_errors do
            ohlcv = extract_ohlcv(SQA::Stock.new(ticker: ticker_param.upcase))
            indicators = calculate_all_indicators(ohlcv)
            detected_patterns = detect_candlestick_patterns(ohlcv)

            filter_indicators_by_period(ohlcv.dates, indicators, period)
              .merge(period: period, patterns: detected_patterns).to_json
          end
        end

        # POST /api/backtest/:ticker - run a single strategy backtest
        def api_backtest_response(ticker_param, strategy_name = 'RSI')
          with_api_errors do
            stock = SQA::Stock.new(ticker: ticker_param.upcase)
            results = run_backtest(stock, resolve_strategy(strategy_name))

            backtest_result_payload(results).to_json
          end
        end

        # GET /api/analyze/:ticker - market regime, seasonal, FPOP, and risk analysis
        def api_analyze_response(ticker_param)
          with_api_errors do
            analyze_payload(SQA::Stock.new(ticker: ticker_param.upcase)).to_json
          end
        end

        # POST /api/compare/:ticker - backtest several strategies and rank by return
        def api_compare_response(ticker_param)
          with_api_errors do
            stock = SQA::Stock.new(ticker: ticker_param.upcase)
            results = comparable_strategies.filter_map do |name, strategy_class|
              safe_strategy_comparison(stock, name, strategy_class)
            end

            results.sort_by { |r| -r[:return] }.to_json
          end
        end

        # Resolve strategy name to class
        def resolve_strategy(strategy_name)
          case strategy_name.upcase
          when 'SMA' then SQA::Strategy::SMA
          when 'EMA' then SQA::Strategy::EMA
          when 'MACD' then SQA::Strategy::MACD
          when 'BOLLINGERBANDS' then SQA::Strategy::BollingerBands
          when 'KBS' then SQA::Strategy::KBS
          else SQA::Strategy::RSI # 'RSI' and any unrecognized name both fall back to RSI
          end
        end

        # Calculate all technical indicators, padded to the full history length
        def calculate_all_indicators(ohlcv)
          IndicatorSeries.new(ohlcv).to_h
        end

        # Detect the 20 most recent candlestick patterns
        def detect_candlestick_patterns(ohlcv)
          CandlestickScanner.new(ohlcv).detect
        end

        # Filter indicators by period
        def filter_indicators_by_period(dates, indicators, period)
          PeriodFilter.new(period).apply_to_series(dates, indicators)
        end

        # Analyze FPOP (Future Period Loss/Profit)
        def analyze_fpop(stock, prices)
          dates = stock.df["timestamp"].to_a.map(&:to_s)
          fpop_data = SQA::FPOP.fpl_analysis(prices, fpop: FpopForecast::PERIOD)

          FpopForecast.new(dates, prices, fpop_data).entries
        end

        private

        # Run the block, turning any error into a 500 JSON error response
        def with_api_errors
          yield
        rescue => e
          status 500
          { error: e.message }.to_json
        end

        # Run a backtest of +strategy+ on +stock+ with the standard settings
        def run_backtest(stock, strategy)
          SQA::Backtest.new(stock: stock, strategy: strategy, **BACKTEST_SETTINGS).run
        end

        # The /api/analyze/:ticker payload for +stock+
        def analyze_payload(stock)
          prices = stock.df["adj_close_price"].to_a

          {
            regime: regime_payload(SQA::MarketRegime.detect(stock)),
            seasonal: seasonal_payload(SQA::SeasonalAnalyzer.analyze(stock)),
            fpop: analyze_fpop(stock, prices),
            risk: calculate_analyze_risk_metrics(prices)
          }
        end

        # Build the JSON-ready payload for a single backtest run
        def backtest_result_payload(results)
          {
            total_return: results.total_return,
            annualized_return: results.annualized_return,
            sharpe_ratio: results.sharpe_ratio,
            max_drawdown: results.max_drawdown,
            win_rate: results.win_rate,
            total_trades: results.total_trades,
            profit_factor: results.profit_factor,
            avg_win: results.avg_win,
            avg_loss: results.avg_loss
          }
        end

        # Risk metrics block used by the /api/analyze/:ticker response
        def calculate_analyze_risk_metrics(prices)
          returns = PriceMath.daily_returns(prices)

          {
            var_95: SQA::RiskManager.var(returns, confidence: 0.95),
            sharpe_ratio: SQA::RiskManager.sharpe_ratio(returns),
            max_drawdown: SQA::RiskManager.max_drawdown(prices)[:max_drawdown]
          }
        end

        # Regime block used by the /api/analyze/:ticker response
        def regime_payload(regime)
          {
            type: regime[:type],
            volatility: regime[:volatility],
            strength: regime[:strength_score],
            trend: regime[:trend_score]
          }
        end

        # Seasonal block used by the /api/analyze/:ticker response
        def seasonal_payload(seasonal)
          {
            best_months: seasonal[:best_months],
            worst_months: seasonal[:worst_months],
            best_quarters: seasonal[:best_quarters],
            has_pattern: seasonal[:has_seasonal_pattern]
          }
        end

        # Strategy classes available for the /api/compare/:ticker response
        def comparable_strategies
          {
            'RSI' => SQA::Strategy::RSI,
            'SMA' => SQA::Strategy::SMA,
            'EMA' => SQA::Strategy::EMA,
            'MACD' => SQA::Strategy::MACD,
            'BollingerBands' => SQA::Strategy::BollingerBands
          }
        end

        # One strategy's comparison result, or nil when its backtest fails
        def safe_strategy_comparison(stock, name, strategy_class)
          strategy_comparison_result(stock, name, strategy_class)
        rescue StandardError
          nil
        end

        # Run and summarize one strategy's backtest for the compare response
        def strategy_comparison_result(stock, name, strategy_class)
          strategy_comparison_summary(name, run_backtest(stock, strategy_class))
        end

        # Summarize one strategy's backtest results for the compare response
        def strategy_comparison_summary(name, result)
          {
            strategy: name,
            return: result.total_return,
            sharpe: result.sharpe_ratio,
            drawdown: result.max_drawdown,
            win_rate: result.win_rate,
            trades: result.total_trades
          }
        end
      end
    end
  end
end
