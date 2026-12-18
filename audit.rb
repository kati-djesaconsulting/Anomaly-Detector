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
        results << check_ds_invert_above_floor(conduit, nodes)

    end

    results
end

def count_results(results,kind)
    results.count { |r| r[:result] == kind}
end

#the most serious result for one object: finding beats not evaluated beats pass
def worst_result(results, object)
    mine = results.select {|r| r[:object] == object}

    if mine.any? {|r| r[:result] == :finding}
        :finding
    elsif mine.any? {|r| r[:result] == :not_evaluated}
        :not_evaluated
    else
        :pass
    end
end


