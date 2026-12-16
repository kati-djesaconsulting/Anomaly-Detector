require 'minitest/autorun'
require_relative 'anomaly_rules'

class AnomalyRulesTest < Minitest::Test
  # --- floor_below_ground ---

  def test_floor_below_ground_passes_when_floor_is_lower
    node = { node_id: "T1", ground_level: 50.0, chamber_floor: 48.0 }
    result = check_floor_below_ground(node)
    assert_equal :pass, result[:result]
  end

  def test_floor_below_ground_finding_when_floor_is_higher
    node = { node_id: "T2", ground_level: 50.0, chamber_floor: 51.0 }
    result = check_floor_below_ground(node)
    assert_equal :finding, result[:result]
  end

  def test_floor_below_ground_not_evaluated_when_ground_is_nil
    node = { node_id: "T3", ground_level: nil, chamber_floor: 48.0 }
    result = check_floor_below_ground(node)
    assert_equal :not_evaluated, result[:result]
  end

  # --- ground_level_present ---

  def test_ground_level_present_passes_when_level_is_a_number
    node = { node_id: "T4", ground_level: 50.0, chamber_floor: 48.0 }
    result = check_ground_level_present(node)
    assert_equal :pass, result[:result]
  end

  def test_ground_level_present_finding_when_level_is_nil
    node = { node_id: "T5", ground_level: nil, chamber_floor: 48.0 }
    result = check_ground_level_present(node)
    assert_equal :finding, result[:result]
  end

  # --- gradient_downhill ---

  def test_gradient_passes_when_pipe_runs_downhill
    conduit = { id: "T6", us_invert: 50.0, ds_invert: 48.0, conduit_length: 100.0 }
    result = check_gradient(conduit)
    assert_equal :pass, result[:result]
  end

  def test_gradient_finding_when_pipe_runs_uphill
    conduit = { id: "T7", us_invert: 48.0, ds_invert: 50.0, conduit_length: 100.0 }
    result = check_gradient(conduit)
    assert_equal :finding, result[:result]
  end

  def test_gradient_not_evaluated_when_length_is_zero
    conduit = { id: "T8", us_invert: 50.0, ds_invert: 48.0, conduit_length: 0.0 }
    result = check_gradient(conduit)
    assert_equal :not_evaluated, result[:result]
  end

  def test_gradient_not_evaluated_when_length_is_nil
    conduit = { id: "T9", us_invert: 50.0, ds_invert: 48.0, conduit_length: nil }
    result = check_gradient(conduit)
    assert_equal :not_evaluated, result[:result]
  end

  #conduit height present

  def test_height_passes_when_height_is_positive
    conduit = { id: "T10", conduit_height: 300}
    result = check_conduit_height(conduit)
    assert_equal :pass, result[:result]
  end

  def test_height_finding_when_height_is_nil
    conduit = { id: "T11", conduit_height: nil}
    result = check_conduit_height(conduit)
    assert_equal :finding, result[:result]
  end

  def test_height_finding_when_height_is_zero
    conduit = {id: "T12", conduit_height: 0}
    result = check_conduit_height(conduit)
    assert_equal :finding, result[:result]
  end

end