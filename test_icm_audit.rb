#lets icm_audit.rb run on a Mac by pretending to be ICM.
require_relative 'fake_icm'
require_relative 'icm_adapter'

#a stand-in for ICM's WSApplication
class WSApplication
  def self.version
    'fake-1.0'
  end

  #this now gives a version number and a field list, or the new field check would stop it
  def self.current_network
    FakeNetwork.new(
      {
        'hw_node' => [
          FakeRowObject.new('MH01', { 'ground_level' => 52.4, 'chamber_floor' => 50.1 }),
          FakeRowObject.new('MH02', { 'ground_level' => nil,  'chamber_floor' => 49.6 })
        ],
        'hw_conduit' => [
          FakeRowObject.new('MH01.1', { 'us_node_id' => 'MH01', 'ds_node_id' => 'MH02',
            'us_invert' => 50.1, 'ds_invert' => 50.3, 'conduit_length' => 40.0, 'conduit_height' => 300 })
        ]
      },
        REQUIRED_FIELDS
    )
  end
end

#now run the real ICM script, unchanged
load File.join(__dir__, 'icm_audit.rb')