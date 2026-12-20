# frozen_string_literal: true

module SqaDemo
  module Sinatra
    module Helpers
      module Formatting
        def format_percent(value)
          sprintf("%.2f%%", value)
        end

        def format_currency(value)
          sprintf("$%.2f", value)
        end

        def format_number(value)
          value.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse
        end

        # Formatter for each comparison value type; unknown types fall back to #to_s
        COMPARE_FORMATS = {
          currency: ->(value) { sprintf('$%.2f', value) },
          currency_billions: ->(value) { sprintf('$%.2fB', value / 1_000_000_000.0) },
          percent: ->(value) { sprintf('%.2f%%', value) },
          percent_sign: ->(value) { "#{'+' if value >= 0}#{sprintf('%.2f', value)}%" },
          percent_from_decimal: ->(value) { sprintf('%.1f%%', value * 100) },
          decimal_2: ->(value) { sprintf('%.2f', value) },
          decimal_3: ->(value) { sprintf('%.3f', value) },
          number: ->(value) { value.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse }
        }.freeze

        # Format comparison value based on type
        def format_compare_value(value, format_type)
          return '-' if value.nil?

          COMPARE_FORMATS.fetch(format_type, :to_s.to_proc).call(value)
        end

        # Find best/worst tickers for a given metric
        def find_extremes(stocks_data, key, higher_is_better)
          return [nil, nil] if higher_is_better.nil?

          values = stocks_data.map { |t, d| [t, d[key]] }.compact
          return [nil, nil] if values.empty?

          sorted = values.sort_by { |_, v| v }
          if higher_is_better
            [sorted.last[0], sorted.first[0]]  # best is highest, worst is lowest
          else
            [sorted.first[0], sorted.last[0]]  # best is lowest, worst is highest
          end
        end
      end
    end
  end
end
