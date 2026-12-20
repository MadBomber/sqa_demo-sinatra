# frozen_string_literal: true

module SqaDemo
  module Sinatra
    module Routes
      module Api
        # One JSON endpoint: the helper it calls and the request params passed to it,
        # in order, each with the default used when the request omits it
        JsonRoute = Data.define(:verb, :path, :handler, :param_defaults) do
          # The helper's arguments, read from the request params
          def arguments(params)
            param_defaults.map { |key, default| params.fetch(key, default) }
          end
        end

        ROUTES = [
          # Get stock data
          JsonRoute.new(:get, '/api/stock/:ticker', :api_stock_response, { ticker: nil, period: 'all' }),
          # Get technical indicators
          JsonRoute.new(:get, '/api/indicators/:ticker', :api_indicators_response, { ticker: nil, period: 'all' }),
          # Run backtest
          JsonRoute.new(:post, '/api/backtest/:ticker', :api_backtest_response, { ticker: nil, strategy: 'RSI' }),
          # Run market analysis
          JsonRoute.new(:get, '/api/analyze/:ticker', :api_analyze_response, { ticker: nil }),
          # Compare strategies
          JsonRoute.new(:post, '/api/compare/:ticker', :api_compare_response, { ticker: nil })
        ].freeze

        def self.registered(app)
          ROUTES.each { |route| register_route(app, route) }
        end

        # Define one JSON endpoint on +app+
        def self.register_route(app, route)
          app.public_send(route.verb, route.path) do
            content_type :json
            send(route.handler, *route.arguments(params))
          end
        end
      end
    end
  end
end
