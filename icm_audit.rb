#ICM anomaly audit - read only
#run inside ICM: open a network, then Network > Run Ruby script... and pick this file
#it reads nodes and conduits, run every rule, prints a summary and saves a CSN 
#it never calls transaction_begin, write or commit, so the network is not changed

require 'csv'
require_relative 'icm_adapter'
require_relative 'audit'

net = WSApplication.current_network

nodes, conduits, links = read_network(net)
results = run_all_checks(nodes, conduits, links)

puts "Nodes read: #{nodes.length}"
puts "Conduits read: #{conduits.length}"
puts "Links of all types read: #{links.length}"

#an empty network usually means the wrong table name or no network open - say so loudly
if nodes.empty? && conduits.empty?
    puts "WARNING: no nodes or conduits were read. Is a model network open?"
end

pass_count = count_results(results, :pass)
finding = count_results(results, :finding)
not_eval = count_results(results, :not_evaluated)

puts "Checks run: #{results.length}"
puts "Pass: #{pass_count}"
puts "Finding: #{finding}"
puts "Not evaluated: #{not_eval}"

#the counts must add up - if not, a rule returned something unexpected
if pass_count + finding + not_eval != results.length
    puts "WARNING: counts do not add up to the number of checks."
end

results.each do |r|
    if r[:result] == :finding
        puts "FINDING #{r[:object]} (#{r[:rule]}): #{r[:message]}"
    end
end

#save the full report next to this script
#File.dirname(__FILE__) is this script's own path and File.dirname is the folder it is in, so the CSV lands beside the script, wherever you put it
report_path = File.join(File.dirname(__FILE__), 'icm_anomaly_report.csv')
CSV.open(report_path, 'w') do |csv|
    csv << ['rule', 'object', 'result', 'message']
    results.each do |r|
        csv << [r[:rule], r[:object], r[:result], r[:message]]
    end
end

puts "Report saved to #{report_path}"
