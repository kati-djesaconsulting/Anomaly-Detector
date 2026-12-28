
# icm_adapter.rb
# Converts InfoWorks ICM row objects into ordinary Ruby hashes.
# Read-only: never modifies the network.

#this moves the field list from icm_fields.rb into the adapter, so the list lives next to the code that reads those fields:
#every ICM field this adapter reads. If ICM does not have one of these
#the rules would quietly get nil, so icm_audit.rb stops instead

REQUIRED_FIELDS = {
    'hw_node' => ['node_id', 'ground_level', 'chamber_floor', 'node_type'],
    'hw_conduit' => ['us_node_id', 'ds_node_id', 'link_suffix', 'us_invert', 'ds_invert', 'conduit_length', 'conduit_height']
}

#returns a list like ["hw_conduit.conduit_height"] - empty when everything is there
def missing_fields(net)
    missing = []
    REQUIRED_FIELDS.each do |table_name, wanted|
        names = net.table(table_name).fields.map { |f| f.name}
        wanted.each do |field|
            #whenever you add a field to node_to_hash or conduit_to_hash, add it to REQUIRED_FIELDS too
            missing << "#{table_name}.#{field}" unless names.include?(field) #unless means 'if not'
        end
    end
    missing
end

def node_to_hash(ro)
  {
    node_id: ro.id,
    node_type: ro['node_type'], # Reads the node type from ICM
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

#reads one table, recording whether it worked, so a failure is reported instead of hidden
def read_stage(stages, name)
    items = yield
    stages << { stage: name, status: 'ok', count: items.length }
    items
rescue => e
    stages << { stage: name, status: 'failed', count: 0, error: e.message }
    []
end

#like read_network, but also returns a list of stages and whether each succeeded
def read_network_with_stages(net)
    stages = []
    nodes    = read_stage(stages, 'hw_node')    { net.row_objects('hw_node').map { |ro| node_to_hash(ro) } }
    conduits = read_stage(stages, 'hw_conduit') { net.row_objects('hw_conduit').map { |ro| conduit_to_hash(ro) } }
    links    = read_stage(stages, '_links')     { net.row_objects('_links').map { |ro| link_to_hash(ro) } }
    [nodes, conduits, links, stages]
end

#IDs that appear more than once - a native key must be unique
def duplicate_ids(items, key)
    items.group_by { |item| item[key] }.select { |id, group| group.length > 1 }.keys
end