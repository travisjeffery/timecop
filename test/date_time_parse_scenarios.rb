module DateTimeParseScenarios

  def test_date_time_parse_sunday_after_travel
    assert_equal DateTime.parse("2008-08-31"), DateTime.parse('Sunday')
    assert_equal DateTime.parse("2008-08-31"), DateTime.parse('Sun')
  end

  def test_date_time_parse_monday_after_travel
    assert_equal DateTime.parse("2008-09-01"), DateTime.parse('Monday')
    assert_equal DateTime.parse("2008-09-01"), DateTime.parse('Mon')
  end

  def test_date_time_parse_tuesday_after_travel
    assert_equal DateTime.parse("2008-09-02"), DateTime.parse('Tuesday')
    assert_equal DateTime.parse("2008-09-02"), DateTime.parse('Tue')
  end

  def test_date_time_parse_wednesday_after_travel
    assert_equal DateTime.parse("2008-09-03"), DateTime.parse('Wednesday')
    assert_equal DateTime.parse("2008-09-03"), DateTime.parse('Wed')
  end

  def test_date_time_parse_thursday_after_travel
    assert_equal DateTime.parse("2008-09-04"), DateTime.parse('Thursday')
    assert_equal DateTime.parse("2008-09-04"), DateTime.parse('Thu')
  end

  def test_date_time_parse_friday_after_travel
    assert_equal DateTime.parse("2008-09-05"), DateTime.parse('Friday')
    assert_equal DateTime.parse("2008-09-05"), DateTime.parse('Fri')
  end

  def test_date_time_parse_saturday_after_travel
    assert_equal DateTime.parse("2008-09-06"), DateTime.parse('Saturday')
    assert_equal DateTime.parse("2008-09-06"), DateTime.parse('Sat')
  end

  def test_date_time_parse_with_additional_args
    assert_equal DateTime.parse("2008-09-06", false), DateTime.parse('Saturday')
    assert_equal DateTime.parse("2008-09-06", false), DateTime.parse('Sat')
  end

  def test_date_time_parse_10
    assert_equal DateTime.parse("2008-09-10"), DateTime.parse('10')
  end

  def test_date_time_parse_october_10
    assert_equal DateTime.parse("2008-10-10"), DateTime.parse('October 10')
  end

  def test_date_time_parse_1010
    assert_equal DateTime.parse("2008-10-10"), DateTime.parse('1010')
  end

  def test_date_time_parse_10_slash_10
    assert_equal DateTime.parse("2008-10-10"), DateTime.parse('10/10')
  end

  def test_date_time_parse_Date_10_slash_10
    assert_equal DateTime.parse("2008-10-10"), DateTime.parse('Date 10/10')
  end

  def test_date_time_parse_time_only_scenario
    assert_equal DateTime.parse("2008-09-01T15:00:00"), DateTime.parse('15:00:00')
  end

  def test_date_time_parse_hhmm_uses_frozen_date_not_real_clock
    real_now = Time.now_without_mock_time.utc
    offset = 12 * 3600 + 30
    freeze_time = real_now.hour >= 12 ? real_now - offset : real_now + offset

    Timecop.freeze(freeze_time) do
      expected = DateTime.new(freeze_time.year, freeze_time.month, freeze_time.day, 1, 0, 0, 0)
      assert_equal expected, DateTime.parse('01:00')
    end
  end

  def test_date_time_parse_hhmm_format_returns_correct_time
    assert_equal DateTime.new(2008, 9, 1, 0, 0, 0), DateTime.parse('00:00')
    assert_equal DateTime.new(2008, 9, 1, 1, 0, 0), DateTime.parse('01:00')
    assert_equal DateTime.new(2008, 9, 1, 12, 30, 0), DateTime.parse('12:30')
    assert_equal DateTime.new(2008, 9, 1, 23, 59, 0), DateTime.parse('23:59')
  end

  def test_date_time_parse_month_year
    assert_equal DateTime.parse("2012-12-01"), DateTime.parse('DEC 2012')
  end

  def test_date_time_parse_wday_with_hour
    assert_equal DateTime.parse("2008-09-06T13:00:00"), DateTime.parse('Saturday 13:00')
  end

  def test_date_time_parse_complete_dates_ignore_mocked_date
    {
      '2020-W10-3 14:30' => DateTime.new(2020, 3, 4, 14, 30),
      '2020-123 14:30'   => DateTime.new(2020, 5, 2, 14, 30),
      "'20 14:30"        => DateTime.new(2020, 1, 1, 14, 30)
    }.each do |str, expected|
      assert_equal expected, DateTime.parse(str), str
    end
  end

  def test_date_time_parse_partial_dates_keep_parsed_time
    dates = {
      ''         => [2008, 9, 1],
      'Oct 12 '  => [2008, 10, 12],
      '12th '    => [2008, 9, 12],
      'October ' => [2008, 10, 1]
    }
    times = {
      '3pm'            => [15],
      '14:30'          => [14, 30],
      '14:30:15.25'    => [14, 30, Rational(61, 4)],
      '14:30:00+09:00' => [14, 30, 0, '+09:00'],
      '14:30:60'       => [14, 30, 59], # DateTime has no leap seconds
      '24:00'          => [24]
    }

    dates.to_a.product(times.to_a).each do |(date, ymd), (time, hms)|
      expected = DateTime.new(*ymd, *hms)
      parsed = DateTime.parse(date + time)
      assert_equal expected, parsed, date + time
      assert_equal expected.offset, parsed.offset, date + time
    end
  end

  def test_date_time_parse_non_string_raises_expected_error
    assert_raises(TypeError) { DateTime.parse(Object.new) }
  end

  def test_datetime_parse_nil_raises_type_error
    assert_raises(TypeError) { DateTime.parse(nil) }
  end

  def test_date_time_parse_with_start_argument
    parsed = DateTime.parse("2010-09-10T10:00:00", true, Date::GREGORIAN)
    assert_equal DateTime.new(2010, 9, 10, 10), parsed
    assert_equal Date::GREGORIAN, parsed.start
  end

  def test_date_time_parse_partial_dates_apply_start_argument
    ['10', 'October 10', 'Saturday', 'Saturday 13:00', '13:00', '13:00:05'].each do |str|
      assert_equal Date::GREGORIAN, DateTime.parse(str, true, Date::GREGORIAN).start, str
      assert_equal Date::ITALY, DateTime.parse(str).start, str
    end
  end

  def test_date_time_parse_with_limit_keyword
    skip_unless_date_parse_limit_supported
    assert_equal DateTime.new(2008, 9, 10), DateTime.parse('10', limit: 10)
    assert_raises(ArgumentError) { DateTime.parse('10' * 20, limit: 5) }
  end
end
