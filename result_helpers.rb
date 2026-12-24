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