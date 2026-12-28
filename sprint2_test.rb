require 'minitest/autorun'
require 'tmpdir'
require_relative 'fake_icm'
require_relative 'icm_adapter'
require_relative 'target_check'
require_relative 'manifest'

class Sprint2Test < Minitest::Test
    def test_duplicate_ids_are_found
        items = [{id: "A"}, {id: "B"}, {id: "A"}]
        assert_equal ["A"], duplicate_ids(items, :id)
    end

    def test_failed_stage_is_recorded_not_hidden
        stages = []
        items = read_stage(stages, 'hw_pump') {
            raise "table not found"
        }
        assert_equal [], items
        assert_equal 'failed', stages.first[:status]
        assert_equal 'table not found', stages.first[:error]
    end

    def test_wrong_network_name_is_rejected
        mo = FakeModelObject.new('Network A', 7, 41, 41)
        net = FakeNetwork.new({})
        problems = check_target(mo, net, {network_name: 'Network B', scenario: 'Base'})
        assert_equal 1, problems.length
    end

    def test_old_local_copy_is_rejected
        mo = FakeModelObject.new('Network A', 7, 40, 41)
        net = FakeNetwork.new({})
        problems = check_target(mo, net, {network_name: 'Network A', scenario: 'Base'})
        assert_match(/latest is 41/, problems.first)
    end

    def test_matching_target_has_no_problems
        mo = FakeModelObject.new('Network A', 7, 41, 41)
        net = FakeNetwork.new({})
        assert_equal [], check_target(mo, net, {
            network_name: 'Network A', scenario: 'Base'
        })
    end

    def test_code_hash_changes_when_a_file_changes
        Dir.mktmpdir do |dir|
            File.write(File.join(dir, 'config.rb'), "A = 1")
            before = code_hashes(dir)['config.rb']
            File.write(File.join(dir, 'config.rb'), "A = 2")
            refute_equal before, code_hashes(dir)['config.rb']
        end
    end
end


