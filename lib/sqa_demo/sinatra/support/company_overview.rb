# frozen_string_literal: true

module SqaDemo
  module Sinatra
    # A stock's company overview plus the company name and exchange drawn from it,
    # falling back to the ticker lookup when the overview is empty
    class CompanyOverview
      # +raw_overview+ is SQA::Stock#overview (string or symbol keys, or nil)
      def initialize(raw_overview, ticker)
        @overview = Hash(raw_overview).transform_keys(&:to_sym)
        @ticker = ticker
      end

      def to_h
        source = identity_source
        { company_name: source[:name]&.strip, overview: @overview, exchange: source[:exchange] }
      end

      # The overview itself, or the ticker lookup ({} when unknown) when the overview is empty
      def identity_source
        return @overview unless @overview.empty?

        SQA::Ticker.lookup(@ticker) || {}
      end
    end
  end
end
