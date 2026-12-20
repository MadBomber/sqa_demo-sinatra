# frozen_string_literal: true

require_relative 'period_filter'
require_relative 'price_math'

module SqaDemo
  module Sinatra
    # Oldest-first price/volume columns of one stock, as plain Arrays
    Ohlcv = Data.define(:dates, :opens, :highs, :lows, :closes, :volumes) do
      # Build from an SQA::Stock (or anything with a #df whose columns respond to #to_a)
      def self.from_stock(stock)
        df = stock.df
        new(
          dates: df["timestamp"].to_a.map(&:to_s),
          opens: df["open_price"].to_a,
          highs: df["high_price"].to_a,
          lows: df["low_price"].to_a,
          closes: df["adj_close_price"].to_a,
          volumes: df["volume"].to_a
        )
      end

      # The columns in declaration order
      def columns
        [dates, opens, highs, lows, closes, volumes]
      end

      # A copy holding only the rows that fall inside +period+ (see PeriodFilter)
      def for_period(period)
        self.class.new(*PeriodFilter.new(period).apply(*columns))
      end

      # High, low and close columns, the argument triple most TA-Lib indicators take
      def hlc
        [highs, lows, closes]
      end

      # Open, high, low and close columns, the arguments of TA-Lib candlestick functions
      def ohlc
        [opens, highs, lows, closes]
      end

      # Left-pad an indicator +series+ with nil to the length of the history
      def pad(series)
        Array.new(closes.length - series.length, nil) + series
      end

      # Mean daily volume, rounded to an Integer
      def average_volume
        (volumes.sum.to_f / volumes.length).round
      end

      # Percent return over this calendar year (see PriceMath.ytd_return)
      def ytd_return(year: Date.today.year)
        PriceMath.ytd_return(dates, closes, year: year)
      end

      # The series keyed the way the /api/stock JSON names them
      def to_series_h
        { dates: dates, open: opens, high: highs, low: lows, close: closes, volume: volumes }
      end
    end
  end
end
