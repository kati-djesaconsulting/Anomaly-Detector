require 'minitest/autorun'
require 'json'
require 'tmpdir'
require_relative 'audit'
require_relative 'report_writer'

class Sprint1Test < Minitest::Test
    def test_floor_rule_not_applicable_for_outfall
        node = {node_id: "O1", node_type: "Outfall", ground_level: 50.0, chamber_floor: 48.0}

        assert_equal :not_applicable, check_floor_below_ground(node)[:result]
    end

    def test_nan_counts_as_missing
        node = { node_id: "N1", ground_level: Float::NAN, chamber_floor: 48.0}
        assert_equal :not_evaluated, check_floor_below_ground(node)[:result]
    end

    def test_zero_and_negative_levels_are_valid
        node = { node_id: "N2", ground_level: 0.0, chamber_floor: -2.5}
        assert_equal :pass, check_floor_below_ground(node)[:result]
    end

    def test_mm_to_m
        assert_in_delta 0.3, mm_to_m(300), 0.0001
    end

    def test_config_is_valid
        assert validate_config
    end

    def test_every_result_has_a_stable_id
        nodes = [{node_id: "N1", ground_level: 50.0, chamber_floor: 48.0}]
        results = run_all_checks(nodes, [], [])
        assert_equal "ground_level_present:N1", results.first[:finding_id]
        assert_equal results.map {|r| r[:finding_id]}, run_all_checks(nodes, [], []).map { |r| r[:finding_id] }
    end

    def test_eligible_excludes_not_applicable
        results = [
            {rule: "r", object: "A", result: :pass},
            {rule: "r", object: "B", result: :not_applicable}
        ]

        s = summary_by_rule(results).first
        assert_equal 1, s[:eligible]
        assert_equal 1, s[:evaluated]
    end

    def test_json_report_can_be_read_back
        results = [{ finding_id: "r:A", rule: "r", object: "A", result: :finding, message: "m" }]
        Dir.mktmpdir do |dir|
        path = File.join(dir, "r.json")
        write_json_report(results, { network: "test" }, path)
        data = JSON.parse(File.read(path))
        assert_equal "test", data["run"]["network"]
        assert_equal "finding", data["results"].first["result"]
        end
    end
end