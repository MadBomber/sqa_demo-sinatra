# frozen_string_literal: true

require 'date'

module SqaDemo
  module Sinatra
    # FPOP (Future Period Loss/Profit) block of the /api/analyze/:ticker response:
    # the last few predictions checked against the actual next-day move, then the
    # upcoming (unverifiable) predictions dated on the next trading days.
    class FpopForecast
      PERIOD = 10
      HISTORY = 5
      FLAT_BAND = 0.1        # percent move still counted as FLAT
      CORRECT_TOLERANCE = 1.0 # percent error still counted as a correct prediction
      PREDICTION_KEYS = %i[direction magnitude risk interpretation].freeze
      UNVERIFIED = { actual_change: nil, actual_direction: nil, correct: nil, is_future: true }.freeze

      # +dates+ are YYYY-MM-DD strings, +fpop_data+ is SQA::FPOP.fpl_analysis output
      def initialize(dates, prices, fpop_data)
        @dates = dates
        @prices = prices
        @fpop_data = fpop_data
      end

      def entries
        historical + future
      end

      # The last HISTORY predictions that can be checked against the next day's price
      def historical
        count = [HISTORY, @dates.length - 1].min
        start = @dates.length - count - 1

        (start...(start + count)).filter_map { |idx| historical_entry(idx) if verifiable?(idx) }
      end

      # True when prediction +idx+ and the price after it both exist
      def verifiable?(idx)
        idx.between?(0, last_verifiable_index)
      end

      # The last index with both a prediction and a following price
      def last_verifiable_index
        [@fpop_data.length - 1, @prices.length - 2].min
      end

      # Prediction +idx+ checked against the move from price idx to price idx + 1
      def historical_entry(idx)
        prediction = @fpop_data[idx]
        actual_change = percent_change(@prices[idx], @prices[idx + 1])

        { date: @dates[idx + 1] }.merge(prediction_fields(prediction)).merge(
          actual_change: actual_change.round(2),
          actual_direction: direction_of(actual_change),
          correct: (prediction[:magnitude] - actual_change).abs <= CORRECT_TOLERANCE,
          is_future: false
        )
      end

      # The last PERIOD predictions, dated on the trading days after the history
      def future
        future_dates = trading_days_after(@dates.last, PERIOD)

        @fpop_data.last(PERIOD).each_with_index.map do |prediction, i|
          { date: future_dates[i] }.merge(prediction_fields(prediction)).merge(UNVERIFIED)
        end
      end

      # The predicted fields copied from one fpop_data entry
      def prediction_fields(prediction)
        PREDICTION_KEYS.to_h { |key| [key, prediction[key]] }
      end

      # Percent change from +from+ to +to+
      def percent_change(from, to)
        ((to - from) / from) * 100
      end

      # 'UP', 'DOWN' or 'FLAT' for a percent change
      def direction_of(change)
        return 'UP' if change > FLAT_BAND
        return 'DOWN' if change < -FLAT_BAND

        'FLAT'
      end

      # The next +count+ weekday dates (YYYY-MM-DD) after +last_date_str+
      def trading_days_after(last_date_str, count)
        first = Date.parse(last_date_str) + 1
        (first..).lazy.reject { |date| date.saturday? || date.sunday? }.first(count).map(&:to_s)
      end
    end
  end
end
