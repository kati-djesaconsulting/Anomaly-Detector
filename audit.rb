require_relative 'anomaly_rules'

def run_all_checks(nodes, conduits)
    results = []

    nodes.each do |node|
        results << check_ground_level_present(node)
        results << check_floor_below_ground(node)
    end

    conduits.each do |conduit|
        results << check_gradient(conduit)
        results << check_conduit_height(conduit)

    end

    results
end

def count_results(results,kind)
    results.count { |r| r[:result] == kind}
end