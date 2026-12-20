# frozen_string_literal: true

module SqaDemo
  module Sinatra
    module Routes
      module Pages
        # Per-ticker pages and the helper that renders each
        TICKER_PAGES = {
          '/dashboard/:ticker' => :dashboard_page_response, # dashboard for a specific ticker
          '/analyze/:ticker' => :analyze_page_response,     # analysis page
          '/backtest/:ticker' => :backtest_page_response,   # backtest page
          '/company/:ticker' => :company_page_response      # company details page
        }.freeze

        def self.registered(app)
          # Home / Dashboard
          app.get('/') { erb :index }

          # Portfolio optimizer
          app.get('/portfolio') { erb :portfolio }

          # Stock comparison page (compare multiple tickers)
          app.get('/compare') { compare_page_response(params.fetch(:tickers, '')) }

          TICKER_PAGES.each { |path, handler| register_ticker_page(app, path, handler) }
        end

        # Define a GET page that passes the :ticker path param to +handler+
        def self.register_ticker_page(app, path, handler)
          app.get(path) { send(handler, params[:ticker]) }
        end
      end
    end
  end
end
