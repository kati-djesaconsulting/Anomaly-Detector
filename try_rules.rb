require_relative 'asset_data'
require_relative 'anomaly_rules'

#count/filter results
results = []

NODES.each do |node|
    results << check_ground_level_present(node)
    results << check_floor_below_ground(node)
end

CONDUITS.each do |conduit|
    results << check_gradient(conduit)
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
