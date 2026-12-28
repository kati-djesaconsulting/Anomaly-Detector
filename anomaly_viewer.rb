require 'glimmer-dsl-libui'

require_relative 'asset_data'
require_relative 'audit'
require_relative 'result_helpers'

include Glimmer

@results = run_all_checks(NODES, CONDUITS, LINKS)

FILTERS = {
  "All"           => nil,
  "Findings"      => :finding,
  "Not evaluated" => :not_evaluated,
  "Pass"          => :pass
}

# Screen colours for each result
RESULT_COLOURS = {
  finding:       { r: 200, g: 40,  b: 40 },    # red
  not_evaluated: { r: 150, g: 150, b: 150 },   # grey
  pass:          { r: 46,  g: 160, b: 67 },    # green
  not_applicable: { r: 210, g: 210, b: 215 }   # light grey
}

def rows_for(choice)
  kind = FILTERS[choice]
  shown = @results.select { |r| kind.nil? || r[:result] == kind }
  shown.map { |r| [r[:result].to_s, r[:object], r[:rule], r[:message]] }
end

def find_node(id)
  NODES.find { |node| node[:node_id] == id }
end

#map positions are 0-100; turn them into pixels for the drawing's size
def to_pixels(node, width, height)
  margin = 40
  [margin + node[:x] / 100.0 * (width - 2 * margin),
   margin + node[:y] / 100.0 * (height - 2 * margin)]
end

window("Anomaly Detector - #{count_results(@results, :finding)} findings", 1200, 600) {
  margined true

  vertical_box {
    padded true

    group('Summary') {
      stretchy false
      horizontal_box {
        padded true
        label("Checks run: #{@results.length}")
        label("Pass: #{count_results(@results, :pass)}")
        label("Finding: #{count_results(@results, :finding)}")
        label("Not evaluated: #{count_results(@results, :not_evaluated)}")
      }
    }

    horizontal_box {
      padded true

      #LEFT: network drawing 
      group('Network') {
        area {
          on_draw do |params|
            w = params[:area_width]
            h = params[:area_height]

            rectangle(0, 0, w, h) { fill r: 245, g: 246, b: 248 }   #background

            #pipes first, so the manholes sit on top of them
            CONDUITS.each do |conduit|
              x1, y1 = to_pixels(find_node(conduit[:us_node_id]), w, h)
              x2, y2 = to_pixels(find_node(conduit[:ds_node_id]), w, h)
              colour = RESULT_COLOURS[worst_result(@results, conduit[:id])]
              line(x1, y1, x2, y2) { stroke colour.merge(thickness: 6) }
            end

            # manholes
            NODES.each do |node|
              x, y = to_pixels(node, w, h)
              colour = RESULT_COLOURS[worst_result(@results, node[:node_id])]
              circle(x, y, 12) {
                fill colour
                stroke r: 40, g: 40, b: 40, thickness: 1.5
              }
              text(x - 18, y + 16, 60) {
                string(node[:node_id]) { font size: 12; color :black }
              }
            end #finish manhole loop
            
            #legend (bottom-left)
            [["Finding", :finding], ["Not evaluated", :not_evaluated], ["Pass", :pass]].each_with_index do |(name, kind), i|
              lx = 15 + i * 130 #each item 130 pixels further right
              ly = h - 20 #20 pixels up from the bottom
              circle(lx + 6, ly, 6) {fill RESULT_COLOURS[kind]}
              text(lx + 18, ly - 8, 110) {
                string(name) {font size: 11; color :black}
              }
            end
          end #finishes on_draw
        }
      }

      #RIGHT: filter + results table 
      vertical_box {
        padded true

        horizontal_box {
          stretchy false
          padded true
          label('Show:') { stretchy false }
          combobox {
            stretchy false
            items FILTERS.keys
            selected 0
            on_selected do |c|
              @table.cell_rows = rows_for(c.selected_item)
            end
          }
        }

        group('Results') {
          @table = table {
            text_column('Result')
            text_column('Object')
            text_column('Rule')
            text_column('Message')
            cell_rows rows_for("All")
          }
        }
      }
    }
  }
}.show
