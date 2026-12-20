# frozen_string_literal: true

module SqaDemo
  module Sinatra
    # One TA-Lib candlestick function and how to label its matches.
    # +signal+ is 'bullish', 'bearish', 'neutral', or :directional (the sign of the match decides).
    CandlestickPattern = Data.define(:indicator, :name, :signal) do
      # The bullish/bearish/neutral label for a non-zero TA-Lib match value
      def signal_for(value)
        return signal unless signal == :directional

        value.positive? ? 'bullish' : 'bearish'
      end

      # The detected-pattern entry for a non-zero match +value+ on +date+
      def match(value, date)
        { date: date, pattern: name, signal: signal_for(value), strength: value.abs }
      end
    end

    # Scans a price history for candlestick patterns, most recent first
    class CandlestickScanner
      PATTERNS = [
        CandlestickPattern.new(:cdl_doji, 'Doji', 'neutral'),
        CandlestickPattern.new(:cdl_hammer, 'Hammer', 'bullish'),
        CandlestickPattern.new(:cdl_shootingstar, 'Shooting Star', 'bearish'),
        CandlestickPattern.new(:cdl_engulfing, 'Engulfing', :directional),
        CandlestickPattern.new(:cdl_morningstar, 'Morning Star', 'bullish'),
        CandlestickPattern.new(:cdl_eveningstar, 'Evening Star', 'bearish'),
        CandlestickPattern.new(:cdl_harami, 'Harami', :directional),
        CandlestickPattern.new(:cdl_3whitesoldiers, 'Three White Soldiers', 'bullish'),
        CandlestickPattern.new(:cdl_3blackcrows, 'Three Black Crows', 'bearish'),
        CandlestickPattern.new(:cdl_piercing, 'Piercing', 'bullish'),
        CandlestickPattern.new(:cdl_darkcloudcover, 'Dark Cloud Cover', 'bearish'),
        CandlestickPattern.new(:cdl_marubozu, 'Marubozu', :directional)
      ].freeze

      def initialize(ohlcv, patterns: PATTERNS)
        @ohlcv = ohlcv
        @patterns = patterns
      end

      # The +limit+ most recent matches across all patterns
      def detect(limit = 20)
        matches = @patterns.flat_map { |pattern| matches_for(pattern) }
        matches.sort_by! { |entry| entry[:date] }.reverse!
        matches.first(limit)
      end

      # Every match of one pattern across the history
      def matches_for(pattern)
        dates = @ohlcv.dates
        series(pattern).each_with_index.filter_map do |value, i|
          pattern.match(value, dates[i]) unless value.nil? || value.zero?
        end
      end

      # The pattern's TA-Lib values, left-padded with nil to the history length
      def series(pattern)
        @ohlcv.pad(SQAI.public_send(pattern.indicator, *@ohlcv.ohlc))
      end
    end
  end
end
