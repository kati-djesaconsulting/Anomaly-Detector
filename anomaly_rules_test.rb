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

  #ds_invert_above_floor
  def test_invert_passes_when_above_floor
    nodes = [{node_id: "N1", chamber_floor: 49.0}]
    conduit = {id: "T13", ds_node_id: "N1", ds_invert: 49.5}
    result = check_ds_invert_above_floor(conduit, nodes)
    assert_equal :pass, result[:result]
  end

  def test_invert_finding_when_below_floor
    nodes = [{node_id: "N1", chamber_floor: 49.0}]
    conduit = {id: "T14", ds_node_id: "N1", ds_invert: 48.5}
    result = check_ds_invert_above_floor(conduit, nodes)
    assert_equal :finding, result[:result]
  end

  def test_invert_not_evaluated_when_floor_missing
    nodes = [{node_id: "N1", chamber_floor: nil}]
    conduit = {id: "T15", ds_node_id: "N1", ds_invert: 48.5}
    result = check_ds_invert_above_floor(conduit, nodes)
    assert_equal :not_evaluated, result[:result]
  end

  def test_invert_not_evaluated_when_manhole_not_found
    nodes = [{node_id: "N1", chamber_floor: 49.0}]
    conduit = {id: "T15", ds_node_id: "NOPE", ds_invert: 48.5} #data can point at a manhole that is missing and not crash, should say "couldn't check"
    result = check_ds_invert_above_floor(conduit, nodes)
    assert_equal :not_evaluated, result[:result]
  end

  #this rule call goes straight inside assert_equal
  def test_us_invert_passes_when_above_floor
    nodes = [{node_id: "N1", chamber_floor: 49.0}]

    conduit = {id: "T17", us_node_id: "N1", us_invert: 49.5}
    assert_equal :pass,
    check_us_invert_above_floor(conduit, nodes) [:result]
  end

  def test_us_invert_finding_when_below_floor
    nodes = [{node_id: "N1", chamber_floor: 49.0}]
    conduit = {id: "T18", us_node_id: "N1", us_invert: 48.5}
    assert_equal :finding,
    check_us_invert_above_floor(conduit,nodes)[:result]
  end

  def test_us_invert_not_evaluated_when_node_not_found
    nodes = [{node_id: "N1", chamber_floor: 49.0}]
    conduit = {id: "T19", us_node_id: "NOPE", us_invert: 48.5}
    assert_equal :not_evaluated, 
    check_us_invert_above_floor(conduit,nodes)[:result]
  end

  #conduit_length_present
  def test_length_passes_when_positive
    assert_equal :pass,
    check_conduit_length_present({id: "T20", conduit_length: 40.0})[:result]
  end

  def test_length_finding_when_nil
    assert_equal :finding,
    check_conduit_length_present({ id: "T21", conduit_length: nil})[:result]
  end

  def test_length_finding_when_zero
    assert_equal :finding,
    check_conduit_length_present({id: "T22", conduit_length: 0.0})[:result]
  end

  #node connected
  def test_node_connected_passes_when_a_link_touches_it
    node = {node_id: "N1"}
    links = [{id: "A.1", us_node_id: "A", ds_node_id: "N1"}]
    assert_equal :pass, check_node_connected(node, links)[:result]
  end

  def test_node_connected_finding_when_nothing_touches_it
    node = {node_id: "N1"}
    links = [{id: "A.1", us_node_id: "A", ds_node_id: "B"}]
    assert_equal :finding, check_node_connected(node, links)[:result]
  end

  def test_node_connected_counts_pumps_as_links
    node = {node_id: "PS01"}
    links = [{id: "CS01.2", us_node_id: "CS01", ds_node_id: "PS01"}] #a pump, not a conduit
    assert_equal :pass, check_node_connected(node, links)[:result]
  end

  #node connectivity passes when connected upstream
  def test_node_connected_when_upstream_link_exists
    node = {node_id: "MH01"}
    links = [{us_node_id: "MH01", ds_node_id: "MH02"}]

    result = check_node_connected(node, links)
    
    assert_equal :pass, result[:result]
  end

  #node connectivity passes when connected downstream
  def test_node_connected_when_downstream_link_exists
    node = {node_id: "MH02"}
    links = [{us_node_id: "MH01", ds_node_id: "MH02"}]

    result = check_node_connected(node, links)

    assert_equal :pass, result[:result]

  end

  #node connectiviy finding when isolated
  def test_node_connected_finding_when_no_links_exist
    node = {node_id: "MH05"}

    result = check_node_connected(node, [])

    assert_equal :finding, result[:result]

  end

  #node connectivity not evaluated when links are missing
  def test_node_connected_not_evaluated_when_links_are_nil
    node = {node_id: "MH01"}

    result = check_node_connected(node, nil)

    assert_equal :not_evaluated, result[:result]

  end

  #length passes when positive
  def test_length_passes_when_positive
    conduit = {id: "C01", conduit_length: 50.0}

    result = check_conduit_length_present(conduit)

    assert_equal :pass, result[:result]

  end

  #length finding when missing
  def test_length_finding_when_nil
    conduit = {id: "C01", conduit_length: nil}

    result = check_conduit_length_present(conduit)

    assert_equal :finding, result[:result]
  end

  #length finding when zero
  def test_length_finding_when_zero
    conduit = {id: "C01", conduit_length: 0.0}

    result = check_conduit_length_present(conduit)

    assert_equal :finding, result[:result]
  end

  #upstream invert passes when above floor
  def test_upstream_invert_passes_when_above_floor
    conduit = {id: "C01", us_node_id: "MH01", us_invert: 50.5}
    nodes = [{node_id: "MH01", chamber_floor: 50.0}]

    result = check_us_invert_above_floor(conduit, nodes)

    assert_equal :pass, result[:result]

  end

  #upstream invert finding when below floor
  def test_upstream_invert_finding_when_below_floor
    conduit = {id: "C01", us_node_id: "MH01", us_invert: 49.5}
    nodes = [{node_id: "MH01", chamber_floor: 50.0}]

    result = check_us_invert_above_floor(conduit, nodes)
    assert_equal :finding, result[:result]

  end







end