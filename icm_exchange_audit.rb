
# ICM anomaly audit through ICM Exchange - READ ONLY
# Run from the ICM work machine:
# ICMExchange icm_exchange_audit.rb 123

require_relative 'audit_runner'

# Show the arguments received from ICM Exchange
puts "Arguments received: #{ARGV.inspect}"

# Find the first argument containing only digits
network_id = ARGV.find { |a| a.match?(/\A\d+\z/) }

# Stop if no network ID was provided
raise "Give the network ID, e.g. ICMExchange icm_exchange_audit.rb 123" if network_id.nil?

# Open the current master database
db = WSApplication.open

# Find the model network
mo = db.model_object_from_type_and_id('Model Network', network_id.to_i)

raise "No Model Network with ID #{network_id}" if mo.nil?

net = mo.open

# Always close the network, even if the audit raises an error
begin
  # Explicitly select the base scenario
  net.current_scenario = 'Base'

  # Run the audit
  run_audit(net, File.dirname(File.expand_path(__FILE__)))

ensure
  net.close
end
