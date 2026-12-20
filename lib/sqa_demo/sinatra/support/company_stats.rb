# frozen_string_literal: true

module SqaDemo
  module Sinatra
    # Summary statistics of a price history shown on the company page
    CompanyStats = Data.define(
      :data_start_date, :data_end_date, :total_trading_days,
      :current_price, :all_time_high, :all_time_low,
      :avg_volume, :max_volume, :price_range, :ytd_return
    ) do
      # Build from an Ohlcv
      def self.from_ohlcv(ohlcv)
        dates = ohlcv.dates
        prices = ohlcv.closes
        high = prices.max
        low = prices.min

        new(
          data_start_date: dates.first, data_end_date: dates.last, total_trading_days: dates.length,
          current_price: prices.last, all_time_high: high, all_time_low: low,
          avg_volume: ohlcv.average_volume, max_volume: ohlcv.volumes.max,
          price_range: high - low, ytd_return: ohlcv.ytd_return
        )
      end
    end
  end
end
