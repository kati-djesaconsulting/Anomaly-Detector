require_relative 'hydraulics'

print "What is the diameter of the pipe (m): "
pipe_diameter = gets.chomp.to_f

print "What is the slope: "
pipe_slope = gets.chomp.to_f

flow = pipe_full_flow(diameter: pipe_diameter, slope: pipe_slope)
puts "The pipe's full flow is: #{(flow * 1000).round(2)} l/s"

