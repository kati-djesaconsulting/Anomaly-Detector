#contains individual hydraulic anomaly detection rules
require_relative 'config'
require_relative 'helpers'

def check_ground_level_present(node)
  if node[:ground_level].nil?
    {
      rule: "ground_level_present",
      object: node[:node_id],
      result: :finding,
      message: "Ground level is missing"
    }
  else
    {
      rule: "ground_level_present",
      object: node[:node_id],
      result: :pass,
      message: "Ground level is #{node[:ground_level]} m"
    }
  end
end

def check_floor_below_ground(node)
  if no_chamber?(node)
    {
        rule: "floor_below_ground",
        object: node[:node_id],
        result: :not_applicable,
        message: "#{node[:node_type]} nodes have no chamber"
    }
  elsif !usable?(node[:chamber_floor]) || !usable?(node[:ground_level])
    {rule: "floor_below_ground", object: node[:node_id], result: :not_evaluated,
    message: "Ground level or chamber floor is missing" }
  elsif node[:chamber_floor] > node[:ground_level]
    {rule: "floor_below_ground", object: node[:node_id], result: :finding,
    message: "Floor #{node[:chamber_floor]} m is above ground #{node[:ground_level]} m" }
  else
    {rule: "floor_below_ground", object: node[:node_id], result: :pass,
    message: "Floor is below ground"}
    end
end

def check_gradient(conduit)
  if conduit[:us_invert].nil? || conduit[:ds_invert].nil? ||
     conduit[:conduit_length].nil? || conduit[:conduit_length] <= 0

    {
      rule: "gradient_downhill",
      object: conduit[:id],
      result: :not_evaluated,
      message: "Inverts or length missing, or length is zero"
    }
  else
    gradient = (conduit[:us_invert] - conduit[:ds_invert]) / conduit[:conduit_length]

    if gradient < 0
      {
        rule: "gradient_downhill",
        object: conduit[:id],
        result: :finding,
        message: "Adverse gradient #{gradient.round(4)} m/m"
      }
    else
      {
        rule: "gradient_downhill",
        object: conduit[:id],
        result: :pass,
        message: "Gradient #{gradient.round(4)} m/m"
      }
    end
  end
end

def check_conduit_height(conduit)
  if conduit[:conduit_height].nil?
    {
      rule: "conduit_height_present",
      object: conduit[:id],
      result: :finding,
      message: "Pipe height is missing"
    }
  elsif conduit[:conduit_height] <= 0
    {
      rule: "conduit_height_present",
      object: conduit[:id],
      result: :finding,
      message: "Pipe height must be greater than 0"
    }
  else
    {
      rule: "conduit_height_present",
      object: conduit[:id],
      result: :pass,
      message: "Pipe height is #{conduit[:conduit_height]} mm"
    }
  end
end

def check_ds_invert_above_floor(conduit, nodes)
  ds_node = nodes.find { |n| n[:node_id] == conduit[:ds_node_id] }

  if ds_node.nil? || conduit[:ds_invert].nil? || ds_node[:chamber_floor].nil?
    {
      rule: "ds_invert_above_floor",
      object: conduit[:id],
      result: :not_evaluated,
      message: "Downstream node, invert or floor is missing"
    }
  elsif conduit[:ds_invert] < ds_node[:chamber_floor]
    {
      rule: "ds_invert_above_floor",
      object: conduit[:id],
      result: :finding,
      message: "Invert #{conduit[:ds_invert]} m is below #{ds_node[:node_id]} floor #{ds_node[:chamber_floor]} m"
    }
  else
    {
      rule: "ds_invert_above_floor",
      object: conduit[:id],
      result: :pass,
      message: "Invert is at or above #{ds_node[:node_id]} floor"
    }
  end
end

def check_us_invert_above_floor(conduit, nodes)
  us_node = nodes.find { |n| n[:node_id] == conduit[:us_node_id] }

  if us_node.nil? || conduit[:us_invert].nil? || us_node[:chamber_floor].nil?
    {
      rule: "us_invert_above_floor",
      object: conduit[:id],
      result: :not_evaluated,
      message: "Upstream node, invert or floor is missing"
    }
  elsif conduit[:us_invert] < us_node[:chamber_floor]
    {
      rule: "us_invert_above_floor",
      object: conduit[:id],
      result: :finding,
      message: "Invert #{conduit[:us_invert]} m is below #{us_node[:node_id]} floor #{us_node[:chamber_floor]} m"
    }
  else
    {
      rule: "us_invert_above_floor",
      object: conduit[:id],
      result: :pass,
      message: "Invert is at or above #{us_node[:node_id]} floor"
    }
  end
end

def check_conduit_length_present(conduit)
  if conduit[:conduit_length].nil?
    {
      rule: "conduit_length_present",
      object: conduit[:id],
      result: :finding,
      message: "Pipe length is missing"
    }
  elsif conduit[:conduit_length] <= 0
    {
      rule: "conduit_length_present",
      object: conduit[:id],
      result: :finding,
      message: "Pipe length must be greater than 0 (it is #{conduit[:conduit_length]} m)"
    }
  else
    {
      rule: "conduit_length_present",
      object: conduit[:id],
      result: :pass,
      message: "Pipe length is #{conduit[:conduit_length]} m"
    }
  end
end

def check_node_connected(node, links)
  if links.nil?
    return {
      rule: :node_connected,
      object: node[:node_id],
      result: :not_evaluated,
      message: "Cannot check connectivity because links are missing"
    }
  end

  connected = links.any? do |link|
    link[:us_node_id] == node[:node_id] ||
      link[:ds_node_id] == node[:node_id]
  end

  if connected
    {
      rule: :node_connected,
      object: node[:node_id],
      result: :pass,
      message: "Node is connected"
    }
  else
    {
      rule: :node_connected,
      object: node[:node_id],
      result: :finding,
      message: "No link of any type connects to this node"
    }
  end
end