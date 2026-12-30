
#sprint 3: ICM validation messages as structured evidence. READ ONLY.
require 'csv'

#column headings in the validation CSV exported from ICM.
VALIDATION_COLUMNS = {
    type: 'Type',
    code: 'Code',
    object_type: 'Object type',
    object_id: 'Object ID',
    field: 'Field',
    message: 'Message',
    scenario: 'Scenario',
    priority: 'Priority'
}

#read an exported validation CSV into a list of hashes.
def import_validation_csv(path)
    rows = CSV.read(path, headers: true, encoding: 'bom|utf-8')

    missing = VALIDATION_COLUMNS.values - rows.headers
    raise "Validation export is missing columns: #{missing.join(', ')}" if missing.any?

    rows.each_with_index.map do |row, i|
        record = VALIDATION_COLUMNS.map do |key, heading|
            [key, row[heading]]
        end.to_h

        #check that every imported message has an object ID
        if record[:object_id].to_s.strip.empty?
            raise "Missing object ID on CSV line #{i+2}"
        end

        record[:type] = record[:type].to_s.downcase
        record[:source] = File.basename(path)
        record[:line] = i + 2
        record[:raw] = row.to_h

        record
    end
end

#convert an existing ICM WSValidations collection into hashes.
#this reads existing validation results; it does not run validation.
def validations_to_hashes(vals)
    vals.map do |v|
        {
            type: v.type.to_s.downcase,
            code: v.code,
            object_type: v.object_type,
            object_id: v.object_id,
            field: v.field,
            message: v.respond_to?(:object_message) ? v.object_message : v.message,
            scenario: v.scenario,
            priority: v.priority,
            source: 'native'
        }
    end
end

#known message families.
#the same code can mean different things, so match both code and text.
MESSAGE_CATALOGUE = [
    {
        family: 'ground_level_missing',
        code: 'E1001',
        text: /ground level/i,
        related_rule: 'ground_level_present'
    },
    {
        family: 'floor_above_ground',
        code: 'W2001',
        text: /chamber floor/i,
        related_rule: 'floor_below_ground'
    },
    {
        family: 'gradient_adverse',
        code: 'W2002',
        text: /gradient/i,
        related_rule: 'gradient_downhill'
    }
]

#return a matching catalogue entry, or nil if unknown.
def classify_message(message)
    MESSAGE_CATALOGUE.find do |entry|
        entry[:code] == message[:code] &&
            entry[:text].match?(message[:message].to_s)
    end
end

#add family and mapping status to every message.
#unknown messages remain in the list.
def classify_all(messages)
    messages.map do |m|
        entry = classify_message(m)

        m.merge(
            family: entry ? entry[:family] : 'unknown',
            related_rule: entry ? entry[:related_rule] : nil,
            mapping_status: entry ? 'mapped' : 'unknown'
        )
    end
end

#count messages by scenario and type.
def validation_totals(messages)
    messages.group_by { |m| [m[:scenario], m[:type]] }
            .transform_values(&:length)
end

#link mapped messages to the detector's own results.
def link_to_findings(messages, results)
    messages.map do |m|
        match = results.find do |r|
            r[:object] == m[:object_id] &&
                r[:rule] == m[:related_rule]
        end

        m.merge(detector_result: match ? match[:result] : nil)
    end
end
