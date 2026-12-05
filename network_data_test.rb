require 'minitest/autorun'
require_relative 'hydraulics'
require_relative 'network_data'

class NetworkDataTest < Minitest::Test
  def test_time_labels
    assert_equal "00:00", time_label(0)
    assert_equal "01:15", time_label(5)
    assert_equal "06:00", time_label(24)
  end

  def test_every_pipe_joins_real_nodes
    PIPES.each do |from, to|
      refute_nil find_node(from), "#{from} missing"
      refute_nil find_node(to),   "#{to} missing"
    end
  end

  def test_levels_start_near_dry_weather
    NODES.each do |node|
      assert_in_delta BASE_LEVEL, node_level(node, 0), 0.1
    end
  end

  def test_downstream_node_peaks_later
    upstream   = node_series(find_node("MH01"))
    downstream = node_series(find_node("OUT1"))
    assert upstream.index(upstream.max) < downstream.index(downstream.max)
  end

  def test_cso_reaches_alarm_during_storm
    cso = node_series(find_node("CSO1"))
    assert_equal "ALARM", level_status(cso.max)
  end
end
