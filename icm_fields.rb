#checks that the fields the detector reads really exist in this ICM version.
# READ ONLY. Run inside ICM: Network > Run Ruby script...

net = WSApplication.current_network

# The fields icm_adapter.rb reads, table by table
NEEDED_FIELDS = {
  'hw_node'    => ['node_id', 'ground_level', 'chamber_floor'],
  'hw_conduit' => ['us_node_id', 'ds_node_id', 'link_suffix', 'us_invert',
                   'ds_invert', 'conduit_length', 'conduit_height']
}

NEEDED_FIELDS.each do |table_name, wanted|
  names = net.table(table_name).fields.map { |f| f.name }
  puts "--- #{table_name}: #{names.length} fields in this ICM version ---"

  wanted.each do |field|
    if names.include?(field)
      puts "OK       #{field}"
    else
      puts "MISSING  #{field}"
    end
  end
end

# The full list, so you can spot similar names if something is missing
puts ""
puts "--- all hw_conduit fields ---"
net.table('hw_conduit').fields.each { |f| puts "#{f.name}  (#{f.data_type})" }