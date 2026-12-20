# frozen_string_literal: true

require 'date'

module SqaDemo
  module Sinatra
    # Keeps the rows of parallel arrays whose date falls inside a look-back period.
    # Periods: "30d", "60d", "90d", "1q", "2q", "3q", "4q"; "all" (or anything
    # unrecognized) keeps every row.
    class PeriodFilter
      LOOKBACK_DAYS = {
        '30d' => 30,
        '60d' => 60,
        '90d' => 90,
        '1q' => 63,  # ~3 months = 1 quarter (63 trading days)
        '2q' => 126, # ~6 months = 2 quarters
        '3q' => 189, # ~9 months = 3 quarters
        '4q' => 252  # ~12 months = 4 quarters
      }.freeze

      def initialize(period)
        @lookback = LOOKBACK_DAYS[period]
      end

      # Indices of the +dates+ on or after +cutoff+
      def self.indices_on_or_after(dates, cutoff)
        dates.each_index.select { |i| dates[i] >= cutoff }
      end

      # Filter +dates+ (YYYY-MM-DD strings) and every data array by the same rows
      def apply(dates, *data_arrays)
        arrays = [dates, *data_arrays]
        return arrays unless @lookback && dates.any?

        indices = kept_indices(dates.map { |date| Date.parse(date) })
        arrays.map { |arr| arr.values_at(*indices) }
      end

      # Filter a Hash of named series sharing +dates+; returns { dates:, <name>: ... }
      def apply_to_series(dates, series)
        names, columns = series.to_a.transpose
        [:dates, *names].zip(apply(dates, *columns)).to_h
      end

      # Indices of the parsed dates no older than the look-back from the latest one
      def kept_indices(parsed_dates)
        self.class.indices_on_or_after(parsed_dates, parsed_dates.max - @lookback)
      end
    end
  end
end
