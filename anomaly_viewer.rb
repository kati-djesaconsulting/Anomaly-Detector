require 'glimmer-dsl-libui'
require_relative 'asset_data'
require_relative 'audit'
include Glimmer 

results = run_all_checks(NODES, CONDUITS)

rows = results.map { |r| [r[:object], r[:rule], r[:result].to_s, r[:message]] }

window('Anomaly Detector', 900, 500) {
    margined true

    vertical_box {
        padded true

        group('Summary') {
            stretchy false
            horizontal_box {
                padded true

                label("Checks run: #{results.length}")
                label("Pass: #{count_results(results, :pass)}")
                label("Finding #{count_results(results, :finding)}")
                label("Not evaluated: #{count_results(results, :not_evaluated)}")
            }
        }

        group('Results') {
            table {
                text_column('Object')
                text_column('Rule')
                text_column('Result')
                text_column('Message')
                cell_rows rows
            }
        }
    }
}.show