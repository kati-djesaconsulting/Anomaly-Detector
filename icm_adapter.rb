
# icm_adapter.rb
# Converts InfoWorks ICM row objects into ordinary Ruby hashes.
# Read-only: never modifies the network.

def node_to_hash(ro)
  {
    node_id: ro.id,
    ground_level: ro['ground_level'],
    chamber_floor: ro['chamber_floor']
  }
end

def conduit_to_hash(ro)
  {
    id: ro.id,
    us_node_id: ro['us_node_id'],
    ds_node_id: ro['ds_node_id'],
    us_invert: ro['us_invert'],
    ds_invert: ro['ds_invert'],
    conduit_length: ro['conduit_length'],
    conduit_height: ro['conduit_height']
  }
end

# Extract connectivity information from any link type.
def link_to_hash(ro)
  {
    id: ro.id,
    us_node_id: ro['us_node_id'],
    ds_node_id: ro['ds_node_id']
  }
end

def read_network(net)
  nodes = net.row_objects('hw_node').map do |ro|
    node_to_hash(ro)
  end

  conduits = net.row_objects('hw_conduit').map do |ro|
    conduit_to_hash(ro)
  end

  links = net.row_objects('_links').map do |ro|
    link_to_hash(ro)
  end

  [nodes, conduits, links]
end
