require_relative 'asset_data'
require_relative 'anomaly_rules'
require 'csv'

#count/filter results
results = []

NODES.each do |node|
    results << check_ground_level_present(node)
    results << check_floor_below_ground(node)
end

CONDUITS.each do |conduit|
    results << check_gradient(conduit)
    results << check_conduit_height(conduit)
end

puts "Checks run: #{results.length}"
puts "Pass: #{results.count { |r| r[:result] == :pass }}"
puts "Finding: #{results.count { |f| f[:result] == :finding}}"
puts "Not evaluated: #{results.count { |ne| ne[:result] == :not_evaluated}}"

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