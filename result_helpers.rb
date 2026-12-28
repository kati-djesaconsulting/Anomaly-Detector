#Used for formatting our result output clearer

def count_results(results, status)
  results.count do |result|
    result[:result] == status
  end
end

def worst_result(results, object_id)
  object_results = results.select do |result|
    result[:object] == object_id
  end

  if object_results.any? { |result| result[:result] == :finding }
    :finding
  elsif object_results.any? { |result| result[:result] == :not_evaluated }
    :not_evaluated
  elsif object_results.any? { |r| r[:result] == :pass }
    :pass
else
    :not_applicable
  end
end

#one line per rule. eligible = rule applies; evaluated = it could actually check
def summary_by_rule(results)
  results.group_by { |r| r[:rule]}.map do |rule, rule_results|
    pass = count_results(rule_results, :pass)
    finding = count_results(rule_results, :finding)
    not_evaluated = count_results(rule_results, :not_evaluated)
    not_applicable = count_results(rule_results, :not_applicable)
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

#prints the per-rule table and warns about rules that could not check anything
def print_rule_summary(results)
  puts format("%-24s %5s %8s %9s %5s %9s %10s", "Rule", "Pass", "Finding", "Not eval", "N/A", "Eligible", "Evaluated")
  summary_by_rule(results).each do |s|
    puts format("%-24s %5d %8d %9d %5d %9d %10d", s[:rule], s[:pass], s[:finding],
    s[:not_evaluated], s[:not_applicable], s[:eligible], s[:evaluated])

    if s[:eligible] > 0 && s[:evaluated] == 0
      puts "  WARNING: #{s[:rule]} could not check a single object - look at its fields"
    end
  end
end



