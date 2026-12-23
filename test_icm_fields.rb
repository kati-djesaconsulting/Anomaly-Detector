require_relative 'fake_icm'

class WSApplication
  def self.current_network
    FakeNetwork.new({}, {
      'hw_node'    => ['node_id', 'ground_level', 'chamber_floor', 'x', 'y'],
      'hw_conduit' => ['us_node_id', 'ds_node_id', 'link_suffix', 'us_invert', 'ds_invert', 'conduit_length']
    })
  end
end

load File.join(__dir__, 'icm_fields.rb')