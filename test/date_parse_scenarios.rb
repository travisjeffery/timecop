module DateParseScenarios

  def test_date_parse_sunday_after_travel
    assert_equal Date.parse("2008-08-31"), Date.parse('Sunday')
    assert_equal Date.parse("2008-08-31"), Date.parse('Sun')
  end

  def test_date_parse_monday_after_travel
    assert_equal Date.parse("2008-09-01"), Date.parse('Monday')
    assert_equal Date.parse("2008-09-01"), Date.parse('Mon')
  end

  def test_date_parse_tuesday_after_travel
    assert_equal Date.parse("2008-09-02"), Date.parse('Tuesday')
    assert_equal Date.parse("2008-09-02"), Date.parse('Tue')
  end

  def test_date_parse_wednesday_after_travel
    assert_equal Date.parse("2008-09-03"), Date.parse('Wednesday')
    assert_equal Date.parse("2008-09-03"), Date.parse('Wed')
  end

  def test_date_parse_thursday_after_travel
    assert_equal Date.parse("2008-09-04"), Date.parse('Thursday')
    assert_equal Date.parse("2008-09-04"), Date.parse('Thu')
  end

  def test_date_parse_friday_after_travel
    assert_equal Date.parse("2008-09-05"), Date.parse('Friday')
    assert_equal Date.parse("2008-09-05"), Date.parse('Fri')
  end

  def test_date_parse_saturday_after_travel
    assert_equal Date.parse("2008-09-06"), Date.parse('Saturday')
    assert_equal Date.parse("2008-09-06"), Date.parse('Sat')
  end

  def test_date_parse_with_additional_args
    assert_equal Date.parse("2008-09-06", false), Date.parse('Saturday')
    assert_equal Date.parse("2008-09-06", false), Date.parse('Sat')
  end

  def test_date_parse_10
    assert_equal Date.parse("2008-09-10"), Date.parse('10')
  end

  def test_date_parse_october_10
    assert_equal Date.parse("2008-10-10"), Date.parse('October 10')
  end

  def test_date_parse_1010
    assert_equal Date.parse("2008-10-10"), Date.parse('1010')
  end

  def test_date_parse_10_slash_10
    assert_equal Date.parse("2008-10-10"), Date.parse('10/10')
  end

  def test_date_parse_Date_10_slash_10
    assert_equal Date.parse("2008-10-10"), Date.parse('Date 10/10')
  end

  def test_date_parse_month_year
    assert_equal Date.parse("2012-12-01"), Date.parse('DEC 2012')
  end

  def test_date_parse_complete_dates_ignore_mocked_date
    {
      '2020-W10-3'   => Date.new(2020, 3, 4),
      'Wed 2020-W10' => Date.new(2020, 3, 4),
      '2020-123'     => Date.new(2020, 5, 2),
      "'20"          => Date.new(2020, 1, 1)
    }.each do |str, expected|
      assert_equal expected, Date.parse(str), str
    end
  end

  def test_date_parse_partial_dates_fill_from_mocked_date
    {
      'October'     => Date.new(2008, 10, 1),
      'Sat October' => Date.new(2008, 10, 1),
      '123'         => Date.new(2008, 5, 2),
      '-w-3'        => Date.new(2008, 9, 3)
    }.each do |str, expected|
      assert_equal expected, Date.parse(str), str
    end
  end

  def test_date_parse_iso_week_without_year_fills_from_mocked_date
    begin
      Date.parse_without_mock_date('-W10-3')
    rescue ArgumentError
      skip 'Date.parse does not support ISO weeks without a year on this Ruby' # JRuby 9.4
    end

    assert_equal Date.new(2008, 3, 3), Date.parse('W10')
    assert_equal Date.new(2008, 3, 5), Date.parse('-W10-3')
  end

  def test_date_parse_time_only_raises_argument_error
    assert_raises(ArgumentError) { Date.parse('14:30') }
  end

  def test_date_parse_nil_raises_type_error
    assert_raises(TypeError) { Date.parse(nil) }
  end

  def test_date_parse_non_string_raises_expected_error
    assert_raises(TypeError) { Date.parse(Object.new) }
  end

  def test_date_parse_with_start_argument
    assert_equal Date.new(2010, 9, 10), Date.parse("2010-09-10", true, Date::GREGORIAN)
    assert_equal Date::GREGORIAN, Date.parse("2010-09-10", true, Date::GREGORIAN).start
  end

  def test_date_parse_partial_dates_apply_start_argument
    ['10', 'October 10', 'Saturday', 'DEC 2012'].each do |str|
      assert_equal Date::GREGORIAN, Date.parse(str, true, Date::GREGORIAN).start, str
      assert_equal Date::ITALY, Date.parse(str).start, str
    end
  end

  def test_date_parse_with_limit_keyword
    skip_unless_date_parse_limit_supported
    assert_equal Date.new(2008, 9, 10), Date.parse('10', limit: 10)
    assert_raises(ArgumentError) { Date.parse('10' * 20, limit: 5) }
  end
end
