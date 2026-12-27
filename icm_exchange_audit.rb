#icm anomaly audit through ICM exchange - READ ONLY
#from a command prompt on the owrk machine: ICMExchange icm_exchange_audit.rb 123
#where 123 is the network's ID (select it in the ICM tree, then properties)

require_relative 'audit_runner'

#show what arrived as the arguments differ between exchange versions
puts "Arguments received: #{ARGV.inspect}" #ARGV = list of words typed after the script name

#use the first argument that is a whole number as the network ID
network ID
network_id = ARGV.find { |a| a =~ /\A\d+\z/} #ensures text is only digits
raise "Give the network ID, e.g. ICMExchange icm_exchange_audit.rb 123" if network_id.nl?

db = WSApplication.open #the current master DB
mo = db.model_object_from_type_and_id('Model Network', network_id.to_i)
raise "No Model Network with ID #{network_id}" if mo.nil?

net = mo.open 
#ensure = runs no matter what, even after a raise so network is always closed
begin
    #picks the base scenario on purpose. The sprint plan insists the scenario is always explicit. To check another scenario, puts it name in quotes instead of nil
    net.current_scenario = nl #nil means the base scenario: always say which one
    run audit(net, File.dirname(File.expand_path(__FILE__)))
ensure
    net.close #always close, even ifthe audit stopped with an error end
end