#turns ICM row objects into the hashes our rules use
#read-only: it only reads values, it never writes

def node_to_hash(ro) {
    node_id: ro.id,
    ground_level: ro['ground_level'],
    chamber_floor: ro['chamber_floor']
}
end

def conduit_to_hash(ro) {
    id: ro.id,
    us_node_id: ro['us_node_id'],
    ds_node_id: ro['ds_node_id'],
    us_invert: ro['us_invert'],
    ds_invert: ro['ds_invert'],
    conduit_length: ro['conduit_length'],
    conduit_height: ro['conduit_height']
}
end

def read_network(net)
    nodes = net.row_objects('hw_node').map { |ro| node_to_hash(ro) }
    conduits = net.row_objects('hw_conduit').map {|ro| conduit_to_hash(ro)}
    [nodes, conduits]
end

#any link (conduit, pump, weir...) - only what is needed to know what it connects
def link_to_hash(ro) {
    id: ro.id,
    us_node_id: ro['us_node_id'],
    ds_node_id: ro['ds_node_id']
}
end

def read_network(net)
    nodes = net.row_objects('hw_node').map { |ro| node_to_hash(ro) }
    conduits = net.row_objects('hw_conduit').map { |ro| conduit_to_hash(ro)}
    links = net.row_objects('_links').map {|ro| link_to_hash(ro)}
    [nodes, conduits, links]
end

