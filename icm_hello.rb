#read-only: looks at the open network, changes nothing
net = WSApplication.current_network

nodes = net.row_objects('hw_node')
conduits = net.row_objects('hw_conduit')

puts "Nodes: #{nodes.length}"
puts "Conduits: #{conduits.length}"

#the first 5 nodes, with their ground level and chamber floor
nodes.first(5).each do |ro|
  puts "#{ro.id}  ground: #{ro['ground_level'].inspect}  floor: #{ro['chamber_floor'].inspect}"
end

