# frozen_string_literal: true

module SqaDemo
  module Sinatra
    # JSON-ready payload of the /api/stock/:ticker response
    class StockPayload
      TRADING_DAYS_PER_YEAR = 252

      # +ohlcv+ is the full history; the price series are trimmed to +period+
      def initialize(ticker:, period:, ohlcv:)
        @ticker = ticker
        @period = period
        @ohlcv = ohlcv
        @filtered = ohlcv.for_period(period)
      end

      def to_h
        { ticker: @ticker, period: @period }
          .merge(price_change(@filtered.closes))
          .merge(range_52w(@ohlcv.closes))
          .merge(@filtered.to_series_h)
      end

      # Latest close and its change from the previous close
      def price_change(closes)
        current_price = closes.last
        prev_price = closes[-2]
        change = current_price - prev_price

        { current_price: current_price, change: change, change_percent: (change / prev_price) * 100 }
      end

      # 52-week high/low of +closes+ (the full history rather than the filtered period)
      def range_52w(closes)
        last_year = closes.last(TRADING_DAYS_PER_YEAR)
        { high_52w: last_year.max, low_52w: last_year.min }
      end
    end
  end
end
