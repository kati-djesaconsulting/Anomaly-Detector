require "minitest/autorun"
require "tmpdir"
require_relative "validation_csv"

class ValidationCSVTest < Minitest::Test
  EXAMPLES = File.join(__dir__, "Example")

  def load_example(name)
    ValidationCSV.import(File.join(EXAMPLES, name))
  end

  def test_complete_file_matches_expected_json
    report = load_example("five_rows.json")
    expected = JSON.parse(File.read(File.join(EXAMPLES, "expected.json"), encoding: "UTF-8"))

    assert report["complete"]
    assert_equal expected, report.reject { |key, _| key == "complete" }
  end

  def test_short_file_is_incomplete_and_keeps_both_repeats
    report = load_example("one_missing.json")

    refute report["complete"]
    assert_equal 4, report["seen"]
    assert_equal %w[2056 2056], report["records"].first(2).map { |r| r["code"] }
    assert_includes ValidationCSV.summary(report), "4 of 5 imported."
    assert_includes ValidationCSV.summary(report), "Report incomplete."
  end

  def test_missing_file_fails
    with_csv(nil) { |json| assert_fails(json, "Cannot read CSV") }
  end

  def test_altered_bytes_fail
    with_csv(good_csv + " ", sha: Digest::SHA256.hexdigest(good_csv)) do |json|
      assert_fails(json, "SHA-256 mismatch")
    end
  end

  def test_malformed_csv_fails
    with_csv(%(#{ValidationCSV::HEADINGS.join(',')}\n"unclosed)) do |json|
      assert_fails(json, "Malformed CSV")
    end
  end

  def test_wrong_headings_fail
    with_csv("a,b,c\n1,2,3\n") { |json| assert_fails(json, "Wrong or duplicate") }
  end

  def test_short_row_fails
    with_csv("#{ValidationCSV::HEADINGS.join(',')}\nBase,Error\n") do |json|
      assert_fails(json, "has 2 fields")
    end
  end

  def test_extra_columns_are_kept
    text = "#{ValidationCSV::HEADINGS.join(',')},extra\n#{'x,' * 9}kept\n"
    with_csv(text) do |json|
      assert_equal "kept", ValidationCSV.import(json)["records"][0]["extra"]
    end
  end

  def test_importer_never_calls_icm
    code = File.read(File.join(__dir__, "validation_csv.rb"), encoding: "UTF-8")
    refute_match(/WSApplication|\.validate\b/, code)
  end

  private

  def good_csv
    "#{ValidationCSV::HEADINGS.join(',')}\n"
  end

  def assert_fails(json, message)
    error = assert_raises(ValidationCSV::ImportError) { ValidationCSV.import(json) }
    assert_includes error.message, message
  end

  # Makes a throwaway CSV and description to test one problem at a time
  def with_csv(text, sha: nil)
    Dir.mktmpdir do |dir|
      File.binwrite(File.join(dir, "test.csv"), text) if text
      meta = { source: "Test", file: "test.csv", expected: 1,
               sha256: sha || Digest::SHA256.hexdigest(text.to_s) }
      json = File.join(dir, "test.json")
      File.write(json, JSON.generate(meta))
      yield json
    end
  end
end