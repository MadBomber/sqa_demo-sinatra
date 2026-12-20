# frozen_string_literal: true

require 'sqa'
require 'date'
require_relative '../support/ohlcv'
require_relative '../support/latest_indicators'
require_relative '../support/price_math'
require_relative '../support/company_overview'

module SqaDemo
  module Sinatra
    module Helpers
      module StockLoader
        # Central method to load stock data and company info
        # Returns a hash with :stock, :ticker, :company_name
        # Raises an error if loading fails
        def load_stock(ticker)
          ticker = ticker.upcase
          stock = SQA::Stock.new(ticker: ticker)
          ticker_info = SQA::Ticker.lookup(ticker)
          company_name = ticker_info[:name] if ticker_info

          {
            stock: stock,
            ticker: ticker,
            company_name: company_name
          }
        end

        # Load stock with company overview (for company page and comparison)
        # Returns extended hash with :overview, :exchange
        def load_stock_with_overview(ticker)
          with_company_overview(load_stock(ticker))
        end

        # Extract common price/volume data from stock dataframe
        def extract_ohlcv(stock)
          Ohlcv.from_stock(stock)
        end

        # Calculate basic price metrics
        def calculate_price_metrics(prices)
          current_price = prices.last
          prev_price = prices[-2] || prices.last
          change = current_price - prev_price
          change_pct = prev_price.positive? ? (change / prev_price * 100) : 0

          {
            current_price: current_price,
            prev_price: prev_price,
            change: change,
            change_pct: change_pct,
            high_52w: prices.last(252).max,
            low_52w: prices.last(252).min
          }
        end

        # Calculate YTD return
        def calculate_ytd_return(dates, prices)
          PriceMath.ytd_return(dates, prices)
        end

        # Calculate technical indicators for a stock
        # Returns a hash of indicator values (last value for each)
        def calculate_indicators(highs, lows, prices)
          LatestIndicators.new(highs, lows, prices).to_h
        end

        # Calculate risk metrics
        def calculate_risk_metrics(prices)
          returns = PriceMath.daily_returns(prices)

          {
            sharpe_ratio: safe_indicator { SQA::RiskManager.sharpe_ratio(returns) },
            max_drawdown: safe_indicator { SQA::RiskManager.max_drawdown(prices)[:max_drawdown] }
          }
        end

        # Fetch all comparison data for a single ticker
        # This is used by the compare route for parallel fetching
        def fetch_comparison_data(ticker)
          data = load_stock_with_overview(ticker)

          [ticker, comparison_payload(ticker, data, extract_ohlcv(data[:stock]))]
        rescue => e
          [ticker, { error: e.message }]
        end

        # Safely execute indicator calculation, returning nil on error
        def safe_indicator(&)
          LatestIndicators.safely(&)
        end

        private

        # Add the company overview (symbol keys), name and exchange to a #load_stock result
        def with_company_overview(result)
          result.merge(CompanyOverview.new(result[:stock].overview, result[:ticker]).to_h)
        end

        # Assemble the full per-ticker payload used by the /compare page
        def comparison_payload(ticker, data, ohlcv)
          prices = ohlcv.closes

          { ticker: ticker, company_name: data[:company_name] }
            .merge(comparison_price_fields(calculate_price_metrics(prices), ohlcv))
            .merge(comparison_indicator_fields(calculate_indicators(*ohlcv.hlc)))
            .merge(comparison_fundamental_fields(data[:overview]))
            .merge(comparison_risk_fields(calculate_risk_metrics(prices)))
        end

        # Price/volume/return fields for the comparison payload
        def comparison_price_fields(price_metrics, ohlcv)
          price_metrics.slice(:current_price, :change, :change_pct, :high_52w, :low_52w).merge(
            ytd_return: ohlcv.ytd_return,
            avg_volume: ohlcv.average_volume
          )
        end

        # Technical indicator fields for the comparison payload
        def comparison_indicator_fields(indicators)
          {
            rsi: indicators[:rsi],
            macd: indicators[:macd],
            macd_signal: indicators[:macd_signal],
            macd_hist: indicators[:macd_hist],
            stoch_k: indicators[:stoch_k],
            stoch_d: indicators[:stoch_d],
            sma_50: indicators[:sma_50],
            sma_200: indicators[:sma_200],
            ema_20: indicators[:ema_20],
            bb_upper: indicators[:bb_upper],
            bb_middle: indicators[:bb_middle],
            bb_lower: indicators[:bb_lower],
            adx: indicators[:adx],
            atr: indicators[:atr],
            cci: indicators[:cci],
            willr: indicators[:willr],
            mom: indicators[:mom],
            roc: indicators[:roc]
          }
        end

        # Fundamental data fields (from company overview) for the comparison payload
        def comparison_fundamental_fields(overview)
          {
            pe_ratio: overview[:pe_ratio],
            forward_pe: overview[:forward_pe],
            peg_ratio: overview[:peg_ratio],
            price_to_book: overview[:price_to_book_ratio],
            eps: overview[:eps],
            dividend_yield: overview[:dividend_yield],
            profit_margin: overview[:profit_margin],
            operating_margin: overview[:operating_margin_ttm],
            roe: overview[:return_on_equity_ttm],
            roa: overview[:return_on_assets_ttm],
            market_cap: overview[:market_capitalization],
            beta: overview[:beta],
            analyst_target: overview[:analyst_target_price]
          }
        end

        # Risk metric fields for the comparison payload
        def comparison_risk_fields(risk_metrics)
          {
            sharpe_ratio: risk_metrics[:sharpe_ratio],
            max_drawdown: risk_metrics[:max_drawdown]
          }
        end
      end
    end
  end
end
