require 'time'
require 'date'

class Time #:nodoc:
  class << self
    def mock_time
      mocked_time_stack_item = Timecop.top_stack_item
      mocked_time_stack_item.nil? ? nil : mocked_time_stack_item.time(self)
    end

    alias_method :now_without_mock_time, :now

    def now_with_mock_time
      mock_time || now_without_mock_time
    end

    alias_method :now, :now_with_mock_time

    alias_method :new_without_mock_time, :new

    def new_with_mock_time(*args, **kwargs)
      if args.empty? && kwargs.empty?
        now
      elsif kwargs.any?
        new_without_mock_time(*args, **kwargs)
      else
        new_without_mock_time(*args)
      end
    end

    alias_method :new, :new_with_mock_time
  end
end

class Date #:nodoc:
  class << self
    def mock_date
      mocked_time_stack_item.nil? ? nil : mocked_time_stack_item.date(self)
    end

    alias_method :today_without_mock_date, :today

    def today_with_mock_date
      mock_date || today_without_mock_date
    end

    alias_method :today, :today_with_mock_date

    alias_method :strptime_without_mock_date, :strptime

    def strptime_with_mock_date(str = '-4712-01-01', fmt = '%F', start = Date::ITALY)
      return strptime_without_mock_date(str, fmt, start) unless mocked_time_stack_item

      date_hash = Date._strptime(str, fmt) || {}
      today = mock_date
      kind = strptime_kind(date_hash)
      return (today + (date_hash[:wday] - today.wday)).new_start(start) if kind == :wday

      # Ruby takes the leading parts that are missing from the real date, so supply them from the mocked one
      leading = {
        :ordinal    => [:year],
        :civil      => [:year, :mon],
        :commercial => [:cwyear, :cweek],
        :wnum0      => [:year],
        :wnum1      => [:year]
      }.fetch(kind, []).take_while { |part| date_hash[part].nil? }
      return strptime_without_mock_date(str, fmt, start) if leading.empty?

      leading.each { |part| date_hash[part] = today.public_send(part) }
      directives = {
        :year => '%Y', :mon => '%m', :mday => '%d', :yday => '%j', :cwyear => '%G', :cweek => '%V',
        :cwday => '%u', :wday => '%w', :wnum0 => '%U', :wnum1 => '%W'
      }.select { |part, _| date_hash[part] }
      strptime_without_mock_date(date_hash.values_at(*directives.keys).join(' '), directives.values.join(' '), start)
    end

    alias_method :strptime, :strptime_with_mock_date

    def parse_with_mock_date(*args, **kwargs)
      parsed_date = kwargs.empty? ? parse_without_mock_date(*args) : parse_without_mock_date(*args, **kwargs)
      return parsed_date unless mocked_time_stack_item
      # Date._parse only accepts (string, comp, limit:); the optional `start` is not one of its arguments.
      date_hash = kwargs.empty? ? Date._parse(*args.first(2)) : Date._parse(*args.first(2), **kwargs)
      start = args[2] || Date::ITALY

      result = case
      when date_hash[:year] && date_hash[:mon]
        parsed_date
      when date_hash[:mon] && date_hash[:mday]
        Date.new(mocked_time_stack_item.year, date_hash[:mon], date_hash[:mday])
      when date_hash[:mday]
        Date.new(mocked_time_stack_item.year, mocked_time_stack_item.month, date_hash[:mday])
      when date_hash[:wday]
        closest_wday(date_hash[:wday])
      else
        parsed_date + mocked_time_stack_item.travel_offset_days
      end
      result.new_start(start)
    end

    alias_method :parse_without_mock_date, :parse
    alias_method :parse, :parse_with_mock_date

    def mocked_time_stack_item
      Timecop.top_stack_item
    end

    def closest_wday(wday)
      today = Date.today
      result = today - today.wday
      result += 1 until wday == result.wday
      result
    end

    private

    # The way Ruby completes a partial date: the first of these with the most parts present.
    # Returns nil when Ruby does not use the current date.
    def strptime_kind(date_hash)
      return if date_hash[:leftover] || date_hash[:seconds]

      time = [:hour, :min, :sec]
      kinds = [
        [nil,         time],
        [:ordinal,    [:year, :yday, *time]],
        [:civil,      [:year, :mon, :mday, *time]],
        [:commercial, [:cwyear, :cweek, :cwday, *time]],
        [:wday,       [:wday, *time]],
        [:wnum0,      [:year, :wnum0, :wday, *time]],
        [:wnum1,      [:year, :wnum1, :wday, *time]],
        [nil,         [:cwyear, :cweek, :wday, *time]],
        [nil,         [:year, :wnum0, :cwday, *time]],
        [nil,         [:year, :wnum1, :cwday, *time]]
      ]
      counts = kinds.map { |_, parts| parts.count { |part| date_hash[part] } }
      kind, parts = kinds[counts.index(counts.max)]
      kind if counts.max < parts.size
    end
  end
end

class DateTime #:nodoc:
  class << self
    def mock_time
      mocked_time_stack_item.nil? ? nil : mocked_time_stack_item.datetime(self)
    end

    def now_with_mock_time
      mock_time || now_without_mock_time
    end

    alias_method :now_without_mock_time, :now

    alias_method :now, :now_with_mock_time

    def parse_with_mock_date(*args, **kwargs)
      parsed_date = kwargs.empty? ? parse_without_mock_date(*args) : parse_without_mock_date(*args, **kwargs)
      return parsed_date unless mocked_time_stack_item
      # DateTime._parse only accepts (string, comp, limit:); the optional `start` is not one of its arguments.
      date_hash = kwargs.empty? ? DateTime._parse(*args.first(2)) : DateTime._parse(*args.first(2), **kwargs)
      start = args[2] || Date::ITALY

      result = case
      when date_hash[:year] && date_hash[:mon]
        parsed_date
      when date_hash[:mon] && date_hash[:mday]
        DateTime.new(mocked_time_stack_item.year, date_hash[:mon], date_hash[:mday])
      when date_hash[:mday]
        DateTime.new(mocked_time_stack_item.year, mocked_time_stack_item.month, date_hash[:mday])
      when date_hash[:wday] && date_hash[:hour] && date_hash[:min]
        closest_date = Date.closest_wday(date_hash[:wday]).to_datetime

        DateTime.new(
          closest_date.year, closest_date.month, closest_date.day,
          date_hash[:hour], date_hash[:min]
        )
      when date_hash[:wday]
        Date.closest_wday(date_hash[:wday]).to_datetime
      when date_hash[:hour] && date_hash[:min] && date_hash[:sec]
        DateTime.new(mocked_time_stack_item.year, mocked_time_stack_item.month, mocked_time_stack_item.day, date_hash[:hour], date_hash[:min], date_hash[:sec])
      when date_hash[:hour] && date_hash[:min]
        DateTime.new(mocked_time_stack_item.year, mocked_time_stack_item.month, mocked_time_stack_item.day, date_hash[:hour], date_hash[:min], 0)
      else
        parsed_date + mocked_time_stack_item.travel_offset_days
      end
      result.new_start(start)
    end

    alias_method :parse_without_mock_date, :parse
    alias_method :parse, :parse_with_mock_date

    def mocked_time_stack_item
      Timecop.top_stack_item
    end
  end
end

module Process #:nodoc:
  class << self
    alias_method :clock_gettime_without_mock, :clock_gettime

    def clock_gettime_mock_time(clock_id, unit = :float_second)
      mock_time = case clock_id
                  when Process::CLOCK_MONOTONIC
                    mock_time_monotonic
                  when Process::CLOCK_REALTIME
                    mock_time_realtime
                  end

      return clock_gettime_without_mock(clock_id, unit) unless Timecop.mock_process_clock? && mock_time

      divisor = case unit
                when :float_second, nil
                  1_000_000_000.0
                when :second
                  1_000_000_000
                when :float_millisecond
                  1_000_000.0
                when :millisecond
                  1_000_000
                when :float_microsecond
                  1000.0
                when :microsecond
                  1000
                when :nanosecond
                  1
                else
                  return clock_gettime_without_mock(clock_id, unit)
                end

      (mock_time / divisor)
    end

    alias_method :clock_gettime, :clock_gettime_mock_time

    private

    def mock_time_monotonic
      mocked_time_stack_item = Timecop.top_stack_item
      mocked_time_stack_item.nil? ? nil : mocked_time_stack_item.monotonic
    end

    def mock_time_realtime
      mocked_time_stack_item = Timecop.top_stack_item

      return nil if mocked_time_stack_item.nil?

      t = mocked_time_stack_item.time
      t.to_i * 1_000_000_000 + t.nsec
    end
  end
end
