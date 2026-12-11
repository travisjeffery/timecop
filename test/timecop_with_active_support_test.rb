require 'date'

require 'bundler/setup'
require 'active_support/all'

require_relative "test_helper"
require 'timecop'

class TestTimecopWithActiveSupport < Minitest::Test
  def teardown
    Timecop.return
  end

  def test_travel_does_not_reduce_precision_of_time
    Timecop.travel(1)
    long_ago = Time.now
    sleep(0.001)
    assert long_ago.nsec != Time.now.nsec
  end

  def test_time_now_with_in_when_frozen_at_time_with_zone
    skip "Time.now with in: keyword requires Ruby 2.7+" if RUBY_VERSION < "2.7"
    time = Time.utc(2011, 1, 2, 3, 4, 5).in_time_zone("America/New_York")
    Timecop.freeze(time) do
      now = Time.now(in: "+09:00")
      assert_equal time, now
      assert_equal 32400, now.utc_offset
      assert_equal "EST", time.zone
    end
  end
end
