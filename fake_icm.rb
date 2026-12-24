class FakeRowObject
    attr_reader :id

    def initialize(id, fields)
        @id = id
        @fields = fields
    end

    def [](field_name)
        @fields[field_name]
    end
end

# A pretend field description: ICM's WSFieldInfo has .name and .data_type
FakeFieldInfo = Struct.new(:name, :data_type) #shortcut for a tiny class that just holds two balues

# A pretend table description: ICM's WSTableInfo has .name and .fields
class FakeTableInfo
    attr_reader :name, :fields

    def initialize(name, field_names)
        @name = name
        @fields = field_names.map { |f| FakeFieldInfo.new(f, 'Double') }
    end
end

class FakeNetwork
    def initialize(tables, field_lists = {})
        @tables = tables
        @field_lists = field_lists   # { 'hw_node' => ['node_id', 'ground_level', ...] }
    end

    def row_objects(table_name)
        if table_name == '_links' && !@tables.key?
            ('_links') #like ICM's '_links' category: every link table together
            link_tables = ['hw_conduit', 'hw_pump', 'hw_weir', 'hw_orifice']
            link_tables.flat_map { |t| @tables[t] || []}
        else
            @tables[table_name] || []
        end
    end

    def table(table_name)
        FakeTableInfo.new(table_name, @field_lists[table_name] || [])
    end
end