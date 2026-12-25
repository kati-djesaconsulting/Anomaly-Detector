
# ICM anomaly audit - read only
# Run inside ICM: open a network, then Network > Run Ruby script.
# Reads nodes and links, runs every rule, prints a summary
# and saves a CSV report and a run log.
# It never calls transaction_begin, write or commit.

require 'csv'
require_relative 'icm_adapter'
require_relative 'audit'

net = WSApplication.current_network

# Stop before checking anything if a required field does not exist.
missing = missing_fields(net)

if missing.any?
  raise "Stopped: these fields were not found: #{missing.join(', ')}. Run icm_fields.rb and fix icm_adapter.rb."
end

nodes, conduits, links = read_network(net)
results = run_all_checks(nodes, conduits, links)

# Details of this run.
run_time = Time.now
network_name = net.network_model_object.name
scenario = net.current_scenario
icm_version = WSApplication.version

puts "Network: #{network_name}  Scenario: #{scenario}  ICM: #{icm_version}"
puts "Run at: #{run_time}"
puts "Nodes read: #{nodes.length}"
puts "Conduits read: #{conduits.length}"
puts "Links of all types read: #{links.length}"

# Warn if the network is empty.
if nodes.empty? && conduits.empty?
  puts "WARNING: no nodes or conduits were read. Is a model network open?"
end

# Calculate overall counts using the existing summary method.
summary = summary_by_rule(results)

pass_count = summary.sum { |s| s[:pass] }
finding_count = summary.sum { |s| s[:finding] }
not_evaluated_count = summary.sum { |s| s[:not_evaluated] }

puts "Checks run: #{results.length}"
puts "Pass: #{pass_count}"
puts "Finding: #{finding_count}"
puts "Not evaluated: #{not_evaluated_count}"

# The counts must add up to the number of checks.
if pass_count + finding_count + not_evaluated_count != results.length
  puts "WARNING: counts do not add up to the number of checks."
end

# Print the per-rule summary.
puts ""
print_rule_summary(results)
puts ""

# Print individual findings.
results.each do |r|
  if r[:result] == :finding
    puts "FINDING #{r[:object]} (#{r[:rule]}): #{r[:message]}"
  end
end

# Save the CSV report next to this script.
stamp = run_time.strftime('%Y%m%d_%H%M')
folder = File.dirname(__FILE__)
report_path = File.join(folder, "icm_anomaly_report_#{stamp}.csv")

CSV.open(report_path, 'w') do |csv|
  csv << ['rule', 'object', 'result', 'message']

  results.each do |r|
    csv << [r[:rule], r[:object], r[:result], r[:message]]
  end
end

# Save a short run log.
log_path = File.join(folder, "icm_anomaly_run_#{stamp}.txt")

File.open(log_path, 'w') do |f|
  f.puts "Network: #{network_name}"
  f.puts "Scenario: #{scenario}"
  f.puts "ICM version: #{icm_version}"
  f.puts "Run at: #{run_time}"
  f.puts "Nodes: #{nodes.length}, conduits: #{conduits.length}, links: #{links.length}"
  f.puts "Checks: #{results.length}, pass: #{pass_count}, finding: #{finding_count}, not evaluated: #{not_evaluated_count}"
end

puts "Report saved to #{report_path}"
puts "Run log saved to #{log_path}"
