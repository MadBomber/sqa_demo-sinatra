# frozen_string_literal: true

require 'date'

module SqaDemo
  module Sinatra
    # Small price-series calculations shared by the helpers
    module PriceMath
      module_function

      # Fractional change between each pair of consecutive prices
      def daily_returns(prices)
        prices.each_cons(2).map { |a, b| (b - a) / a }
      end

      # Percent return over the prices dated in +year+ (rounded to 2 places),
      # or nil when fewer than two prices fall in that year
      def ytd_return(dates, prices, year: Date.today.year)
        ytd_prices = dates.each_with_index
                          .select { |d, _| Date.parse(d).year == year }
                          .map { |_, i| prices[i] }
        return unless ytd_prices.length > 1

        first = ytd_prices.first
        ((ytd_prices.last - first) / first * 100).round(2)
      end
    end
  end
end
