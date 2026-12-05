require_relative 'hydraulics'

readings = [
  { time: "10:00", level: 1.2 },
  { time: "10:15", level: 1.6 },
  { time: "10:30", level: 2.1 },
  { time: "10:45", level: 2.6 },
  { time: "11:00", level: 2.8 },
  { time: "11:15", level: 2.3 },
  { time: "11:30", level: 1.9 },
  { time: "11:45", level: 1.4 }
]

# Exercise 1: every reading with its status
readings.each do |reading|
  puts "#{reading[:time]} - #{reading[:level]} m - #{level_status(reading[:level])}"
end

puts ""   # blank line to separate the sections

# Exercise 2: only the alarms
readings.each do |reading|
  if level_status(reading[:level]) == "ALARM"   # same check as your counter...
    puts "ALARM at #{reading[:time]} (#{reading[:level]} m)"   # ...but print instead of count
  end
end

puts ""

# Exercise 3: time of the peak
peak = readings[0]                    # start with the first reading (a whole hash)

readings.each do |reading|
  if reading[:level] > peak[:level]   # compare the LEVELS...
    peak = reading                    # ...but keep the WHOLE reading, so we keep its time
  end
end

puts "Peak: #{peak[:level]} m at #{peak[:time]}"