# frozen_string_literal: true

require_relative '../support/period_filter'

module SqaDemo
  module Sinatra
    module Helpers
      module Filters
        # Filter data arrays by time period
        # period can be: "30d", "60d", "90d", "1q", "2q", "3q", "4q", "all"
        def filter_by_period(dates, *data_arrays, period: 'all')
          PeriodFilter.new(period).apply(dates, *data_arrays)
        end
      end
    end
  end
end
