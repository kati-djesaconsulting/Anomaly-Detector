require_relative 'asset_data'
require_relative 'audit'
require 'csv'

#count/filter results
results = run_all_checks(NODES, CONDUITS)

puts "Checks run: #{results.length}"
puts "Pass: #{count_results(results, :pass)}"
puts "Finding: #{count_results(results, :finding)}"
puts "Not evaluated: #{count_results(results, :not_evaluated)}"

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

puts worst_result(results, "MH03")
puts worst_result(results, "MH03.1")
puts worst_result(results, "MH01")