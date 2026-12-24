require_relative 'asset_data'
require_relative 'audit'
require_relative 'result_helpers'
require 'csv'

#count/filter results
results = run_all_checks(NODES, CONDUITS, LINKS)

puts "Checks run: #{results.length}"
puts "Pass: #{count_results(results, :pass)}"
puts "Finding: #{count_results(results, :finding)}"
puts "Not evaluated: #{count_results(results, :not_evaluated)}"

#new rule-by-rule summary
print_rule_summary(results)

results.each do |r|
    if r[:result] == :finding
        puts "FINDING #{r[:object]} (#{r[:rule]}): #{r[:message]}"
    end
end

CSV.open("anomaly_report.csv", "w") do |csv|
    csv << ["rule", "object", "result", "message"]

    results.each do |r|
        csv << [r[:rule], r[:object], r[:result], r[:message]]
    end
end

puts "Report saved to anomaly_report.csv"
