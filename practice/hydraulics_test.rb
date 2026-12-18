require 'minitest/autorun'
require_relative 'hydraulics'

class HydraulicsTest < Minitest::Test
  # Pipe flow (Manning's equation)
  def test_300mm_pipe_at_1_in_200
    flow = pipe_full_flow(diameter: 0.3, slope: 0.005)
    assert_in_delta 0.068, flow, 0.001
  end

  def test_300mm_pipe_at_1_in_20
    flow = pipe_full_flow(diameter: 0.3, slope: 0.05)
    assert_in_delta 0.216, flow, 0.001
  end

  def test_30mm_pipe_at_1_in_200
    flow = pipe_full_flow(diameter: 0.03, slope: 0.005)
    assert_in_delta 0.00015, flow, 0.00001
  end

  # Level status (alarm thresholds)
  def test_status_ok_below_warning
    assert_equal "OK", level_status(1.0)
  end

  def test_status_warning_exactly_at_2
    assert_equal "WARNING", level_status(2.0)
  end

  def test_status_alarm_exactly_at_2_5
    assert_equal "ALARM", level_status(2.5)
  end

  def test_status_alarm_at_3
    assert_equal "ALARM", level_status(3.0)
  end

  # Status colours
  def test_colour_green_when_ok
    assert_equal({ r: 46, g: 160, b: 67 }, status_colour(1.0))
  end

  def test_colour_amber_exactly_at_2
    assert_equal({ r: 230, g: 150, b: 0 }, status_colour(2.0))
  end

  def test_colour_red_exactly_at_2_5
    assert_equal({ r: 200, g: 40, b: 40 }, status_colour(2.5))
  end
end
