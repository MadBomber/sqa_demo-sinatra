# frozen_string_literal: true

module SqaDemo
  module Sinatra
    # Full-length technical indicator series for the /api/indicators/:ticker response.
    # Each series is left-padded with nil to the length of the price history.
    class IndicatorSeries
      def initialize(ohlcv)
        @ohlcv = ohlcv
      end

      def to_h
        price_indicators.merge(moving_averages, momentum_indicators, volatility_indicators, volume_indicators)
      end

      # Left-pad +arr+ with nil to the full history length
      def pad(arr)
        @ohlcv.pad(arr)
      end

      # RSI, MACD, and Bollinger Bands
      def price_indicators
        prices = @ohlcv.closes
        macd_line, macd_signal, macd_hist = SQAI.macd(prices)
        bb_upper, bb_middle, bb_lower = SQAI.bbands(prices)

        {
          rsi: pad(SQAI.rsi(prices, period: 14)),
          macd: pad(macd_line), macd_signal: pad(macd_signal), macd_hist: pad(macd_hist),
          bb_upper: pad(bb_upper), bb_middle: pad(bb_middle), bb_lower: pad(bb_lower)
        }
      end

      # SMA/EMA/WMA/DEMA/TEMA/KAMA moving averages
      def moving_averages
        prices = @ohlcv.closes

        {
          sma_12: pad(SQAI.sma(prices, period: 12)),
          sma_20: pad(SQAI.sma(prices, period: 20)),
          sma_50: pad(SQAI.sma(prices, period: 50)),
          ema_20: pad(SQAI.ema(prices, period: 20)),
          wma_20: pad(SQAI.wma(prices, period: 20)),
          dema_20: pad(SQAI.dema(prices, period: 20)),
          tema_20: pad(SQAI.tema(prices, period: 20)),
          kama_30: pad(SQAI.kama(prices, period: 30))
        }
      end

      # Stochastic, momentum, CCI, Williams %R, ROC, ADX
      def momentum_indicators
        hlc = @ohlcv.hlc
        prices = @ohlcv.closes
        slowk, slowd = SQAI.stoch(*hlc)

        {
          stoch_slowk: pad(slowk), stoch_slowd: pad(slowd),
          mom_10: pad(SQAI.mom(prices, period: 10)),
          cci_14: pad(SQAI.cci(*hlc, period: 14)),
          willr_14: pad(SQAI.willr(*hlc, period: 14)),
          roc_10: pad(SQAI.roc(prices, period: 10)),
          adx_14: pad(SQAI.adx(*hlc, period: 14))
        }
      end

      # Average True Range
      def volatility_indicators
        { atr_14: pad(SQAI.atr(*@ohlcv.hlc, period: 14)) }
      end

      # OBV, Chaikin A/D, and volume moving averages
      def volume_indicators
        volumes = @ohlcv.volumes

        {
          obv: pad(SQAI.obv(@ohlcv.closes, volumes)),
          ad: pad(SQAI.ad(*@ohlcv.hlc, volumes)),
          vol_sma_12: pad(SQAI.sma(volumes, period: 12)),
          vol_sma_20: pad(SQAI.sma(volumes, period: 20)),
          vol_sma_50: pad(SQAI.sma(volumes, period: 50)),
          vol_ema_12: pad(SQAI.ema(volumes, period: 12)),
          vol_ema_20: pad(SQAI.ema(volumes, period: 20))
        }
      end
    end
  end
end
