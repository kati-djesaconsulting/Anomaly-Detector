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
  else
    :pass
  end
end

def print_rule_summary(results)
    puts
    puts "Rule                       Pass  Finding Not eval"

    rules = results.map { |r| r[:rule]}.uniq

    rules.each do |rule|
        rule_results = results.select { |r| r[:rule] == rule}

        pass = count_results(rule_results, :pass)
        finding = count_results(rule_results, :finding)
        not_eval = count_results(rule_results, :not_evaluated)

        puts "%-27s %4d %8d %8d" % [rule, pass, finding, not_eval]
    end
end

