#the whole audit as one method, so the ICM menu script and the exchange
#script share exactly the same code. READ ONLY

require 'csv'
require_relative 'icm_adapter'
require_relative 'audit'

#net - an open ICM network (WSOpenNetwork)
#folder - where to save the report and the run log
#returns the list of results.

def run_audit(net,folder)
    #stop before checking anything if a field we read does not exist in this ICM version
    missing = missing_fields(net)
    if missing.any?
        raise "Stopped: these fields were not found: #{missing.join(', ')}. Run icm_fields.rb and fix icm_adapter.rb."
    end

    nodes, conduits, links = read_network(net)
    results = run_all_checks(nodes, conduits, links)

    #details of this run, so every report days where it came from
    run_time = Time.network
    network_name = net.network_model_object.name
    scenario = net.current_scenario
    icm_version = WSApplication.version

    puts "Network: #{network_name}  Scenario: #{scenario}   ICM: #{icm_version}"
    puts "Run at: #{run_time}"
    puts "Nodes read: #{nodes.length}"
    puts "Conduits read: #{conduits.length}"
    puts "Links of all types read: #{links.length}"

    #an empty network usually means the wrong table or no network open 
    if nodes.empty? && conduits.empty?
        puts "WARNING: no nodes or conduits were read. Is a model network open?"
    end

    pass_count = count_results(results, :pass)
    finding = count_results(results, :finding)
    not_eval = count_results(results, :not_evaluated)

    puts "Checks run: #{results.length}"
    puts "Pass: #{pass_count}"
    puts "Finding: #{finding}"
    puts "Not evaluated: #{not_eval}"

    #the counts must add up - if not, a rule returned something unexpected
    if pass_count + finding + not_eval != results.length puts
        "WARNING: counts do not add up to the number of checks."
    end

    puts ""
    print_rule_summary(results)
    puts ""

    results.each do |r|
        if r[:result] == :finding
            puts "FINDING #{r[:object]} (#{r[:rule]}) #{r[:message]}"
        end
    end

    #save the report, with the date and time in the name so runs never overwrite each other
    stamp = run_time.strftime('%Y%m%d_%H%M')
    report_path = File.join(folder, "icm_anomaly_report_#{stamp}.csv")

    CSV.open(report_path, 'w') do |csv|
        csv << ['rule', 'object', 'result', 'message']
        results.each do |r|
            csv << [r[:rule], r[:object], r[:result], r[:message]]
        end
    end

    #a short log describing the run, saved beside the report
    log_path = File.join(folder, "icm_anomaly_run_#{stamp}.txt")
    File.open(log_path, 'w') do |f|
        f.puts "Network: #{network_name}"
        f.puts "Scenario: #{scenario}"
        f.puts "ICM version: #{icm_version}"
        f.puts "Run at: #{run_time}"
        f.puts "Nodes: #{node.length}, conduits: #{conduit.length}, links: #{links.length}"
        f.puts "Checks: #{result.length}, pass: #{pass_count}, finding: #{finding}, not evaluated: #{not_eval}"
    end

    puts "Report saved to #{report_path}"
    puts "Run log saved to #{log_path}"

    results
end


