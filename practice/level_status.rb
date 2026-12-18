require_relative 'hydraulics'

levels = [1.2, 1.6, 2.1, 2.6, 2.8, 2.3, 1.9, 1.4]

levels.each do |level|
  puts "#{level} m - #{level_status(level)}"
end

alarm_count = 0

levels.each do |level|
  if level_status(level) == 'ALARM'
    alarm_count += 1
  end
end

puts "Alarm readings: #{alarm_count}"

highest = levels[0]
levels.each do |level|
  if level > highest
    highest = level
  end
end

puts "Highest: #{highest} m"

lowest = levels[0]
levels.each do |level|
  if level < lowest
    lowest = level
  end
end

puts "Lowest: #{lowest} m"
