# The whole audit as one method, so the ICM menu script and the Exchange
# script share exactly the same code. READ ONLY.
require 'fileutils'
require_relative 'icm_adapter'
require_relative 'audit'
require_relative 'report_writer'
require_relative 'manifest'
require_relative 'result_helpers'

# net    - an open ICM network (WSOpenNetwork)
# folder - where to save the reports
# extra  - more run details to record (e.g. target problems from the Exchange script)
# Returns [results, status] where status is 'complete' or 'incomplete'.
def run_audit(net, folder, extra = {})
    validate_config
    code_folder = File.dirname(File.expand_path(__FILE__))

    #stop before checking anything if a field we read does not exist in this ICM version
    missing = missing_fields(net)
    if missing.any?
        raise "Stopped: these fields were not found: #{missing.join(', ')}. Run icm_fields.rb and fix icm_adapter.rb."
    end

    nodes, conduits, links, stages = read_network_with_stages(net)

    #a native key must be unique; duplicates make every later match unreliable
    dup_nodes = duplicate_ids(nodes, :node_id)
    dup_links = duplicate_ids(links, :id)
    stages << { stage: 'unique_ids', status: (dup_nodes + dup_links).empty? ? 'ok' : 'failed',
                count: dup_nodes.length + dup_links.length, duplicates: dup_nodes + dup_links }

    results = run_all_checks(nodes, conduits, links)

    #an incomplete scan must never look like a clean model
    status = stages.all? { |s| s[:status] == 'ok' } ? 'complete' : 'incomplete'

    run_time = Time.now
    mo = net.network_model_object
    run_info = {
        status: status,
        network: mo.name,
        network_id: mo.id,
        commit_id: mo.current_commit_id,
        scenario: net.current_scenario,
        icm_version: WSApplication.version,
        run_at: run_time.to_s,
        nodes: nodes.length,
        conduits: conduits.length,
        links: links.length,
        gradient_tolerance_m_per_m: GRADIENT_TOLERANCE
    }.merge(extra)

    puts "Network: #{run_info[:network]} (ID #{run_info[:network_id]}, commit #{run_info[:commit_id]})"
    puts "Scenario: #{run_info[:scenario]}   ICM: #{run_info[:icm_version]}   Run at: #{run_info[:run_at]}"
    stages.each { |s| puts "Stage #{s[:stage]}: #{s[:status]} (#{s[:count]})#{s[:error] ? ' - ' + s[:error] : ''}" }

    if status == 'incomplete'
        puts "INCOMPLETE SCAN - at least one stage failed. Do not treat the results as a clean model."
    end

    counts = {}
    [:pass, :finding, :not_evaluated, :not_applicable].each { |kind| counts[kind] = count_results(results, kind) }
    puts "Checks run: #{results.length}"
    counts.each { |kind, n| puts "#{kind}: #{n}" }
    if counts.values.sum != results.length
        puts "WARNING: counts do not add up to the number of checks."
    end

    puts ""
    print_rule_summary(results)
    puts ""
    results.each do |r|
        puts "FINDING #{r[:finding_id]}: #{r[:message]}" if r[:result] == :finding
    end

    #each run gets its own folder inside runs/, so runs never overwrite each other
    run_folder = File.join(folder, 'runs', run_time.strftime('%Y%m%d_%H%M%S'))
    FileUtils.mkdir_p(run_folder)
    csv_path      = File.join(run_folder, 'anomaly_report.csv')
    json_path     = File.join(run_folder, 'anomaly_report.json')
    manifest_path = File.join(run_folder, 'manifest.json')

    write_csv_report(results, csv_path)
    write_json_report(results, run_info, json_path)
    write_manifest(manifest_path, run_info, stages, results,
                   ['anomaly_report.csv', 'anomaly_report.json'], code_folder)

    puts "Saved to #{run_folder}"
    [results, status]
end