
require_relative 'anomaly_rules'

# Links = every link of every type (conduits, pumps, weirs...).
# If no list of links is given, conduits are used instead.

def run_all_checks(nodes, conduits, links = conduits)
  results = []

  nodes.each do |node|
    results << check_ground_level_present(node)
    results << check_floor_below_ground(node)
    results << check_node_connected(node, links)
  end

  conduits.each do |conduit|
    results << check_gradient(conduit)
    results << check_conduit_height(conduit)
    results << check_conduit_length_present(conduit)
    results << check_us_invert_above_floor(conduit, nodes)
    results << check_ds_invert_above_floor(conduit, nodes)
  end

  #a stable ID for every result: the same rule on the same object alwyas gets the same ID
  #so two runs can be compared line by line
  results.each { |r| r[:finding_id] = "#{r[:rule]}:#{r[:object]}"}

  results
end

# One line per rule: counts passes, findings and not evaluated.
def summary_by_rule(results)
  results.group_by { |r| r[:rule] }.map do |rule, rule_results|
    pass = rule_results.count { |r| r[:result] == :pass }
    finding = rule_results.count { |r| r[:result] == :finding }
    not_evaluated = rule_results.count { |r| r[:result] == :not_evaluated }
    not_applicable = rule_results.count { |r| r[:result] == :not_applicable }

    {
      rule: rule,
      pass: pass,
      finding: finding,
      not_evaluated: not_evaluated,
      not_applicable: not_applicable,
      eligible: rule_results.length - not_applicable,
      evaluated: pass + finding
    }
  end
end

# Prints the per-rule table and warns about rules that could not check anything.
def print_rule_summary(results)
  puts format("%-24s %6s %8s %8s",
              "Rule", "Pass", "Finding", "Not eval")

  summary_by_rule(results).each do |s|
    puts format("%-24s %6d %8d %8d",
                s[:rule],
                s[:pass],
                s[:finding],
                s[:not_evaluated])

    if s[:pass] + s[:finding] == 0
      puts "  WARNING: #{s[:rule]} could not check a single object - look at its fields"
    end
  end
end
