
# audit.rb

require_relative 'anomaly_rules'

# links = every link of every type (conduits, pumps, weirs...).
# If no list of links is given, conduits are used instead.

def run_all_checks(nodes, conduits, links = conduits)
  results = []

  nodes.each do |node|
    results << check_ground_level_present(node)
    results << check_floor_below_ground(node)
    results << check_node_connected(node, links)
  end

  conduits.each do |conduit|
    results << check_gradient(conduit)
    results << check_conduit_height(conduit)
    results << check_conduit_length_present(conduit)
    results << check_us_invert_above_floor(conduit, nodes)
    results << check_ds_invert_above_floor(conduit, nodes)
  end

  results
end
