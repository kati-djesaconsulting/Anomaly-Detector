#writes results to files. Used by try_rules.rb and audit_runner.rb
require 'csv'
require 'json'

REPORT_COLUMNS = [:finding_id, :rule, :object, :result, :message]

def write_csv_report(results, path)
    CSV.open(path, 'w') do |csv|
        csv << REPORT_COLUMNS.map(&:to_s)
        results.each { |r| csv << REPORT_COLUMNS.map { |c| r[c]}}
    end
end

#JSON keeps the run details and the results togehter in one file that other programs can read
def write_json_report(results, run_info, path)
    data = {
        run: run_info,
        summary: summary_by_rule(results),
        results: results
    }

    File.write(path, JSON.pretty_generate(data))
end