# frozen_string_literal: true

require_relative '../support/company_stats'

module SqaDemo
  module Sinatra
    module Helpers
      module PageHelpers
        MAX_COMPARE_TICKERS = 5

        # GET /dashboard/:ticker
        def dashboard_page_response(ticker_param)
          assign_stock_ivars(load_stock(ticker_param))
          @show_period_selector = true
          erb :dashboard
        rescue => e
          assign_load_error(ticker_param, e)
          erb :error
        end

        # GET /analyze/:ticker
        def analyze_page_response(ticker_param)
          assign_stock_ivars(load_stock(ticker_param))
          erb :analyze
        rescue => e
          assign_load_error(ticker_param, e)
          erb :error
        end

        # GET /backtest/:ticker
        def backtest_page_response(ticker_param)
          assign_stock_ivars(load_stock(ticker_param))
          erb :backtest
        rescue => e
          assign_load_error(ticker_param, e)
          erb :error
        end

        # GET /compare - stock comparison page (compare multiple tickers)
        def compare_page_response(tickers_param)
          tickers = parse_compare_tickers(tickers_param)
          @tickers = tickers.first(MAX_COMPARE_TICKERS)
          @error = compare_tickers_error(tickers)
          return erb :error if @error

          @stocks_data, @errors = fetch_comparison_data_for(@tickers)

          erb :compare
        end

        # GET /company/:ticker
        def company_page_response(ticker_param)
          assign_company_ivars(load_stock_with_overview(ticker_param))
          assign_company_stats(extract_ohlcv(@stock))

          erb :company
        rescue => e
          assign_load_error(ticker_param, e)
          erb :error
        end

        private

        # Assign the common @stock/@ticker/@company_name ivars used by page templates
        def assign_stock_ivars(data)
          @stock = data[:stock]
          @ticker = data[:ticker]
          @company_name = data[:company_name]
        end

        # Assign the stock ivars plus the @overview/@exchange ivars used by the company template
        def assign_company_ivars(data)
          assign_stock_ivars(data)
          @overview = data[:overview]
          @exchange = data[:exchange]
        end

        # Assign the common @error ivar used by the error template
        def assign_load_error(ticker_param, error)
          @error = "Failed to load data for #{ticker_param.upcase}: #{error.message}"
        end

        # Parse and normalize the raw tickers query param into a deduped list of upcased tickers
        def parse_compare_tickers(tickers_param)
          tickers_param.split(/\s+/).map(&:upcase).uniq
        end

        # The error message for an unusable ticker list, or nil when it can be compared
        def compare_tickers_error(tickers)
          return "No tickers provided. Enter up to 5 tickers separated by spaces." if tickers.empty?

          return if tickers.length <= MAX_COMPARE_TICKERS

          "Maximum of 5 tickers allowed for comparison. Please reduce your selection."
        end

        # Fetch comparison data for each ticker in parallel, splitting successes from errors
        def fetch_comparison_data_for(tickers)
          split_comparison_results(tickers.map { |ticker| comparison_thread(ticker) }.map(&:value))
        end

        # Split [ticker, data] pairs into { ticker => data } successes and { ticker => message } errors
        def split_comparison_results(results)
          successes, failures = results.partition { |_ticker, data| !data[:error] }

          [successes.to_h, failures.to_h { |ticker, data| [ticker, data[:error]] }]
        end

        # A thread that fetches the comparison data for one ticker
        def comparison_thread(ticker)
          Thread.new(ticker) { |symbol| fetch_comparison_data(symbol) }
        end

        # Assign the @data_start_date..@ytd_return ivars used by the company template
        def assign_company_stats(ohlcv)
          CompanyStats.from_ohlcv(ohlcv).to_h.each { |name, value| instance_variable_set(:"@#{name}", value) }
        end
      end
    end
  end
end
