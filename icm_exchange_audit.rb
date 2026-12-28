#ICM anomaly audit through ICM Exchange - READ ONLY.
#from a command prompt on the work machine:
#ICMExchange icm_exchange_audit.rb 123 "Expected network name" Base
#123 = network ID (tree > Properties). The name and scenario are optional but recommended:
#if given, the run stops when they do not match.

require_relative 'audit_runner'
require_relative 'target_check'

puts "Arguments received: #{ARGV.inspect}"

#arguments after the network ID, ignoring the product code some Exchange versions add first
args = ARGV.reject { |a| a == 'ICM' }
network_id = args[0]
raise "Give the network ID, e.g. ICMExchange icm_exchange_audit.rb 123" unless network_id =~ /\A\d+\z/

expected = { network_name: args[1], scenario: args[2] || 'Base' }

db = WSApplication.open
mo = db.model_object_from_type_and_id('Model Network', network_id.to_i)
raise "No Model Network with ID #{network_id}" if mo.nil?

net = mo.open
exit_code = 1
begin
    net.current_scenario = (expected[:scenario] == 'Base' ? nil : expected[:scenario])

    problems = check_target(mo, net, expected)
    if problems.any?
        problems.each { |p| puts "TARGET MISMATCH: #{p}" }
        raise "Stopped: the open network is not the requested target."
    end

    results, status = run_audit(net, File.dirname(File.expand_path(__FILE__)), expected_target: expected)
    exit_code = (status == 'complete' ? 0 : 1)
ensure
    net.close
    WSApplication.set_exit_code(exit_code)   #0 = complete scan, 1 = stopped or incomplete
end