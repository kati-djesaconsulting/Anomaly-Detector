require 'minitest/autorun'
require_relative 'validation_csv'

class ValidationCSVTest < Minitest::Test
    def test_reads_all_five_records
        report = ValidationCSV.import("Example/five_rows.json")

        assert_equal 5, report["records"].length
    end
end
