#icm exchange tester
require_relative 'fake_icm'
require_relative 'icm_adapter'

#a pretend network tree object: .open gives the network
FakeNetworkObject = Struct.new(:network) do
  def open
    network
  end
end

class FakeDatabase
  def model_object_from_type_and_id(type, id)
    return nil unless type == 'Model Network' && id == 7
    FakeNetworkObject.new(FakeNetwork.new(
  {
    'hw_node' => [
      FakeRowObject.new('MH01', {
        'ground_level' => 52.4,
        'chamber_floor' => 50.1,
        'node_type' => 'Manhole'
      })
    ],
    'hw_conduit' => []
  },
    REQUIRED_FIELDS
    ))
  end
end

class WSApplication
  def self.version
    'fake-1.0'
  end

  def self.open
    FakeDatabase.new
  end
end

ARGV.replace(['ICM', '7'])   # pretend the command line said: ICMExchange icm_exchange_audit.rb 7
load File.join(__dir__, 'icm_exchange_audit.rb')