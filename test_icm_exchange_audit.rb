# Lets icm_exchange_audit.rb run on a Mac by pretending to be ICM Exchange.
require_relative 'fake_icm'

# A pretend network tree object: .open gives the network
FakeNetworkObject = Struct.new(:network, :name, :id, :current_commit_id, :latest_commit_id) do
  def open
    network
  end
end

class FakeDatabase
  def model_object_from_type_and_id(type, id)
    return nil unless type == 'Model Network' && id == 7
    FakeNetworkObject.new(FakeNetwork.new(
      {
        'hw_node' => [FakeRowObject.new('MH01', { 'ground_level' => 52.4, 'chamber_floor' => 50.1 })],
        'hw_conduit' => []
      },
      REQUIRED_FIELDS
    ), 'Fake test network', 7, 41, 41)
  end
end

class WSApplication
  def self.version
    'fake-1.0'
  end

  def self.set_exit_code(code)
    puts "(exit code #{code})"
  end

  def self.open
    FakeDatabase.new
  end
end

ARGV.replace(['ICM', '7', 'Fake test network', 'Base'])   # pretend: ICMExchange icm_exchange_audit.rb 7 "Fake test network" Base
load File.join(__dir__, 'icm_exchange_audit.rb')