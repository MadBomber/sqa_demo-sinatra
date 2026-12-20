# frozen_string_literal: true

require_relative 'test_helper'

# Unit tests for the plain Ruby objects the Sinatra helpers delegate to
class PeriodFilterTest < Minitest::Test
  DATES = %w[2026-01-01 2026-03-01 2026-05-01 2026-05-20].freeze

  def test_all_keeps_every_row
    assert_equal [DATES, [1, 2, 3, 4]], SqaDemo::Sinatra::PeriodFilter.new('all').apply(DATES, [1, 2, 3, 4])
  end

  def test_lookback_keeps_recent_rows
    assert_equal [DATES.last(2), [3, 4]], SqaDemo::Sinatra::PeriodFilter.new('30d').apply(DATES, [1, 2, 3, 4])
  end

  def test_apply_to_series_names_the_columns
    result = SqaDemo::Sinatra::PeriodFilter.new('30d').apply_to_series(DATES, { rsi: [1, 2, 3, 4] })

    assert_equal({ dates: DATES.last(2), rsi: [3, 4] }, result)
  end
end

class OhlcvTest < Minitest::Test
  def ohlcv
    SqaDemo::Sinatra::Ohlcv.new(
      dates: %w[2026-01-02 2026-01-05], opens: [1, 2], highs: [3, 4],
      lows: [0, 1], closes: [2.0, 3.0], volumes: [10, 21]
    )
  end

  def test_pad_left_fills_with_nil
    assert_equal [nil, 7], ohlcv.pad([7])
  end

  def test_average_volume_rounds
    assert_equal 16, ohlcv.average_volume
  end

  def test_ytd_return
    assert_in_delta 50.0, ohlcv.ytd_return(year: 2026)
  end
end

class FpopForecastTest < Minitest::Test
  def forecast
    fpop = Array.new(3) { { direction: 'UP', magnitude: 1.0, risk: 0.5, interpretation: 'x' } }
    SqaDemo::Sinatra::FpopForecast.new(%w[2026-12-09 2026-12-10 2026-12-11], [10.0, 10.1, 9.0], fpop)
  end

  def test_direction_of
    assert_equal(%w[UP DOWN FLAT], [0.2, -0.2, 0.05].map { |change| forecast.direction_of(change) })
  end

  def test_trading_days_skip_weekends
    assert_equal %w[2026-12-14 2026-12-15], forecast.trading_days_after('2026-12-11', 2)
  end

  def test_historical_entries_are_verified
    entries = forecast.historical

    assert_equal(%w[2026-12-10 2026-12-11], entries.map { |entry| entry[:date] })
    assert_equal([true, false], entries.map { |entry| entry[:correct] })
  end
end

class CandlestickPatternTest < Minitest::Test
  def test_directional_signal_follows_sign
    pattern = SqaDemo::Sinatra::CandlestickPattern.new(:cdl_engulfing, 'Engulfing', :directional)

    assert_equal(%w[bullish bearish], [100, -100].map { |value| pattern.signal_for(value) })
  end

  def test_match_entry
    pattern = SqaDemo::Sinatra::CandlestickPattern.new(:cdl_hammer, 'Hammer', 'bullish')

    assert_equal({ date: 'd', pattern: 'Hammer', signal: 'bullish', strength: 100 }, pattern.match(-100, 'd'))
  end
end

class JsonRouteTest < Minitest::Test
  def test_arguments_apply_defaults
    route = SqaDemo::Sinatra::Routes::Api::JsonRoute.new(:get, '/x', :h, { ticker: nil, period: 'all' })

    assert_equal %w[AAPL all], route.arguments({ ticker: 'AAPL' })
  end
end

class FormattingTest < Minitest::Test
  include SqaDemo::Sinatra::Helpers::Formatting

  def test_format_compare_value
    assert_equal ['-', '$1.50', '+2.00%', '1234'], [
      format_compare_value(nil, :currency), format_compare_value(1.5, :currency),
      format_compare_value(2, :percent_sign), format_compare_value(1234, :unknown)
    ]
  end
end
