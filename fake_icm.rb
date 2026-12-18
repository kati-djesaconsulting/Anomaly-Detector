#a pretend ICM network, so the adapter can be tested without ICM.
#it copies only the bits of ICM the adapter uses: ro.id, ro['field'], and net.row_objects.

class FakeRowObject
    attr_reader :id #let people read ro.id
    
    def initialize(id, fields) #when making oen FakeRowObject it stores the ID and the fields inside the object
        @id = id
        @fields = fields
    end

    def [](field_name)  #what makes ro['ground_level'] work, can define what [] do
        @fields[field_name]
    end
end

class FakeNetwork
    def initialize(tables)
        @tables = tables
    end

    def row_objects(table_name) #returns the list for that table, or an empty list || [] if there isnt one, which is the same as ICM does
        @tables[table_name] || []
    end
end

