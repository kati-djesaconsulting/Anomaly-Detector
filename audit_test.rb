require 'minitest/autorun'
require_relative 'audit'
require_relative 'fake_icm'
require_relative 'icm_adapter'

class AuditTest < Minitest::Test
  def test_summary_counts_each_rule_separately
    results = [
      { rule: "a", object: "X", result: :pass },
      { rule: "a", object: "Y", result: :finding },
      { rule: "b", object: "X", result: :not_evaluated }
    ]
    summary = summary_by_rule(results)
    rule_a = summary.find { |s| s[:rule] == "a" }
    assert_equal 1, rule_a[:pass]
    assert_equal 1, rule_a[:finding]
    assert_equal 2, summary.length
  end

  def test_missing_fields_names_the_missing_one
    net = FakeNetwork.new({}, {
      #adapter now expects node_type, check that a different required field is missing
      'hw_node' => ['node_id', 'ground_level', 'chamber_floor', 'node_type'],
      'hw_conduit' => ['us_node_id', 'ds_node_id', 'link_suffix', 'us_invert', 'ds_invert', 'conduit_length']
    })
    assert_equal ["hw_conduit.conduit_height"], missing_fields(net)
  end

  def test_missing_fields_empty_when_all_present
    net = FakeNetwork.new({}, REQUIRED_FIELDS)
    assert_equal [], missing_fields(net)
  end
end