
# Reads a validation export, classifies it and writes the outputs.
# Run on the Mac or ICM.

require 'csv'
require_relative 'validation_import'

path = ARGV.find { |a| a.end_with?('.csv') }
raise "Give the validation CSV, e.g. ruby validation_report.rb export.csv" if path.nil?

messages = classify_all(import_validation_csv(path))

puts "Messages read: #{messages.length}"

validation_totals(messages).each do |(scenario, type), n|
    puts " #{scenario} / #{type}: #{n}"
end

unknown = messages.select { |m| m[:mapping_status] == 'unknown' }

puts "Mapped: #{messages.length - unknown.length} Unknown: #{unknown.length}"

# Write all classified validation messages.
CSV.open('validation_messages.csv', 'w') do |csv|
    csv << %w[line scenario type code object_type object_id field family mapping_status message]

    messages.each do |m|
        csv << [
            m[:line],
            m[:scenario],
            m[:type],
            m[:code],
            m[:object_type],
            m[:object_id],
            m[:field],
            m[:family],
            m[:mapping_status],
            m[:message]
        ]
    end
end

# Write only messages that could not be mapped.
CSV.open('unknown_messages.csv', 'w') do |csv|
    csv << %w[line scenario type code object_id message]

    unknown.each do |m|
        csv << [
            m[:line],
            m[:scenario],
            m[:type],
            m[:code],
            m[:object_id],
            m[:message]
        ]
    end
end

puts "Saved validation_messages.csv and unknown_messages.csv"
