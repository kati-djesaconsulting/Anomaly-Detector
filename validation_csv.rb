#loads ruby's CSV read, JSON reader, fingerprint (SHA-256) tools
require "csv"
require "json"
require "digest"

module ValidationCSV
    class ImportError < StandardError; end #if error type are failed imports

    #makes a list of strings without typing quote/commas,.freeze stops it being changed
    HEADINGS = %w[scenario type priority code object_type object_id field field_description message].freeze
    TYPES = {"Error" => "errors", "Warning" => "warnings", "Information" => "information"}.freeze

    #--- MAIN METHOD ---
    #this function takes file and turns it into countable records
    def self.import(json_path) #takes path to the JSON description
        meta = read_meta(json_path)
        csv_path = File.join(File.dirname(json_path), meta["file"])
        records = read_records(read_verified_text(csv_path, meta["sha256"]))

        report = {"source" => meta["source"], "expected" => meta["expected"], "seen" => records.size}

        TYPES.each { |type, key| report[key] = records.count { |r| r["type"] == type }}

        report["missing_text"] = records.count { |r| r["message"].strip.empty? }
        report["complete"] = records.size == meta["expected"]
        report["records"] = records #attach the messages
        report
    end

    #--- ONE LINE SUMMARY ---
    def self.summary(report)
        line = "#{report['seen']} of #{report['expected']} imported. " \
           "Errors: #{report['errors']}, warnings: #{report['warnings']}, " \
           "information: #{report['information']}, blank wording: #{report['missing_text']}."
        line += " Report incomplete." unless report["complete"]
        line
    end

    #reading the description
    def self.read_meta(path)
        data = JSON.parse(File.read(path, encoding: "UTF-8")) #text to Ruby data
        meta = data.is_a?(Array) && data.size == 1 ? data.first : data

        #valid checks all three values exist and the right kind
        valid = meta.is_a?(Hash) && meta["file"].is_a?(String) &&
            meta["sha256"].is_a?(String) && meta["expected"].is_a?(Integer)
        #stops when error occurs
        raise ImportError, "Description needs file, sha256 and expected: #{path}" unless valid        
        meta #return it
    rescue SystemCallError, JSON::ParserError => e
        raise ImportError, "Cannot read description #{path}: #{e.message}"
    end

    #checking the file
    def self.read_verified_text(path, expected_sha)
        bytes = File.binread(path) #read the raw bytes, unchanged
        unless Digest::SHA256.hexdigest(bytes).casecmp?(expected_sha)
            raise ImportError, "File has changed (SHA-256 mismatch): #{path}"
        end #calculate the fingerprint and compare it, ignoring upper/lower case

        text = bytes.force_encoding(Encoding::UTF_8) #treat the bytes as UTF-8 text
        raise ImportError, "File is not valid UTF-8: #{path}" unless text.valid_encoding?
        text.delete_prefix("\uFEFF") #remove the invisible start marker and return
    rescue SystemCallError => e #e.g. the file doesn't exist
        raise ImportError, "Cannot read CSV #{path}: #{e.message}"
    end

    #making the records
    #uniq removes repeats, so a smaller size means a heading appears twice
    def self.read_records(text)
        headers, *rows = CSV.parse(text) #first row = headings, the rest = messages
        headers ||= [] #if the file was empty, use an empty list
        missing = HEADINGS - headers #required headings that aren't there
        unless missing.empty? && headers.uniq.size == headers.size
            raise ImportError, "Wrong or duplicated headings (missing: #{missing.join(', ')})"
        end

        rows.each_with_index.map do |row, index| #build one record per row
            unless row.size == headers.size #too few or too many fields?
                raise ImportError, "Record #{index + 1} has #{row.size} fields, expected #{headers.size}"
            end
            {"ordinal" => index + 1}.merge(headers.zip(row.map(&:to_s)).to_h)
        end
    rescue CSV::MalformedCSVError => e #e.g. an unclosed quote
        raise ImportError, "Malformed CSV: #{e.message}"
    end

    private_class_method :read_meta, :read_verified_text, :read_records #helpers: internal only
end

if __FILE__ == $PROGRAM_NAME   # true only if you run this file directly
  abort "Usage: ruby validation_csv.rb DESCRIPTION.json" unless ARGV.size == 1
  begin
    #ARGV holds what you type after the filename
    puts ValidationCSV.summary(ValidationCSV.import(ARGV[0]))   # import and print
  rescue ValidationCSV::ImportError => e
    abort "Import failed. #{e.message}"   # print the reason and exit
  end
end