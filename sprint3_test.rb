require 'minitest/autorun'
require 'tmpdir'
require_relative 'validation_import'

#a pretend ICM validation record (WSValidation)
FakeValidation = Struct.new(:type, :code, :object_type, :object_id, :field, :object_message, :scenario, :priority)

class Sprint3Test < Minitest::Test
    SAMPLE = File.join(__dir__, 'sample_validation_export.csv')

    def test_every_row_is_imported_with_its_line
        messages = import_validation_csv(SAMPLE)
        assert_equal 5, messages.length
        assert_equal 2, messages.first[:line]
        assert_equal 'error', messages.first[:type]
    end

    def test_missing_column_stops_the_import
        Dir.mktmpdir do |dir|
            path = File.join(dir, 'bad_csv')
            File.write(path, "Type,Code\nError,E1\n")
            error = assert_raises(RuntimeError) {
                import_validation_csv(path)
            }
            assert_match(/missing columns/, error.message)
        end
    end

    def test_same_code_with_different_meaning_is_kept_apart
        messages = classify_all(import_validation_csv(SAMPLE))
        w2002 = messages.select {|m| m[:code] == 'W2002'}
        assert_equal ['gradient_adverse', 'unknown'], w2002.map { |m| m[:family] }
    end

    def test_unknown_messages_are_kept_not_dropped
        messages = classify_all(import_validation_csv(SAMPLE))
        assert_equal 5, messages.length
        assert_equal 2, messages.count { |m| m[:mapping_status] == 'unknown' }
    end

    def test_totals_by_scenario_and_type
        totals = validation_totals(import_validation_csv(SAMPLE))
        assert_equal 1, totals[['Base', 'error']]
        assert_equal 3, totals[['Base', 'warning']]
        assert_equal 1, totals[['Base', 'information']]
    end

    def test_message_is_linked_to_the_detector_result
        messages = classify_all(import_validation_csv(SAMPLE))
        results = [{rule: 'ground_level_present', object: 'MH03', result: :finding}]
        linked = link_to_findings(messages, results)
        assert_equal :finding, linked.first[:detector_result]
    end

    def test_native_validations_are_converted
        vals = [FakeValidation.new('Error', 'E1001', 'Node', 'MH03', 'ground_level', 'Ground level is missing', 'Base', 1)]
        list = validations_to_hashes(vals)
        assert_equal 'error', list.first[:type]
        assert_equal 'Ground level is missing',
        list.first[:message]
    end
end

