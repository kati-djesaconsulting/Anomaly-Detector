require_relative 'asset_data'
require_relative 'audit'
require_relative 'report_writer'

validate_config
results = run_all_checks(NODES, CONDUITS, LINKS)

puts "Checks run: #{results.length}"
[:pass, :finding, :not_evaluated, :not_applicable].each do |kind|
    puts "#{kind}: #{count_results(results, kind)}"
end
puts ""
print_rule_summary(results)
puts ""

results.each do |r|
    if r[:result] == :finding
        puts "FINDING #{r[:finding_id]}: #{r[:message]}"
    end
end

write_csv_report(results, "anomaly_report.csv")
write_json_report(results, { source: "asset_data.rb test network" }, "anomaly_report.json")
puts "Reports saved to anomaly_report.csv and anomaly_report.json"