# frozen_string_literal: true

module SqaDemo
  module Sinatra
    # The most recent value of each technical indicator, for the /compare page.
    # An indicator that cannot be calculated is nil.
    class LatestIndicators
      # Run the block, returning nil instead of raising
      def self.safely
        yield
      rescue StandardError
        nil
      end

      def initialize(highs, lows, closes)
        @hlc = [highs, lows, closes]
        @closes = closes
      end

      def to_h
        oscillators.merge(moving_averages, bands, trend_and_volatility)
      end

      # Last value of element +index+ of a multi-series result (nil if unavailable)
      def last_of(series, index)
        self.class.safely { series[index].last }
      end

      # Last value of the series the block returns (nil if it raises)
      def latest
        self.class.safely { yield.last }
      end

      # RSI, MACD, and Stochastic oscillator values
      def oscillators
        macd = self.class.safely { SQAI.macd(@closes) }
        stoch = self.class.safely { SQAI.stoch(*@hlc) }

        {
          rsi: latest { SQAI.rsi(@closes, period: 14) },
          macd: last_of(macd, 0),
          macd_signal: last_of(macd, 1),
          macd_hist: last_of(macd, 2),
          stoch_k: last_of(stoch, 0),
          stoch_d: last_of(stoch, 1)
        }
      end

      # SMA/EMA moving average values
      def moving_averages
        {
          sma_50: latest { SQAI.sma(@closes, period: 50) },
          sma_200: latest { SQAI.sma(@closes, period: 200) },
          ema_20: latest { SQAI.ema(@closes, period: 20) }
        }
      end

      # Bollinger Band values
      def bands
        bbands = self.class.safely { SQAI.bbands(@closes) }

        { bb_upper: last_of(bbands, 0), bb_middle: last_of(bbands, 1), bb_lower: last_of(bbands, 2) }
      end

      # ADX, ATR, CCI, Williams %R, momentum, and ROC values
      def trend_and_volatility
        {
          adx: latest { SQAI.adx(*@hlc, period: 14) },
          atr: latest { SQAI.atr(*@hlc, period: 14) },
          cci: latest { SQAI.cci(*@hlc, period: 14) },
          willr: latest { SQAI.willr(*@hlc, period: 14) },
          mom: latest { SQAI.mom(@closes, period: 10) },
          roc: latest { SQAI.roc(@closes, period: 10) }
        }
      end
    end
  end
end
