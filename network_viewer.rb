# Network Viewer: a small storm-event viewer in the style of a modelling tool.
# Left: node table + time controls.  Right: network schematic + hydrograph.
# Run: ruby network_viewer.rb
require 'glimmer-dsl-libui'
require_relative 'hydraulics'
require_relative 'network_data'
include Glimmer

@step    = 0       # which time step is showing
@playing = false   # is the animation running?

# One colour per node for the hydrograph lines
LINE_COLOURS = [
  { r: 31,  g: 119, b: 180 }, { r: 255, g: 127, b: 14 }, { r: 44,  g: 160, b: 44 },
  { r: 214, g: 39,  b: 40 },  { r: 148, g: 103, b: 189 }, { r: 140, g: 86, b: 75 }
]
GRAPH_MAX_LEVEL = 3.5   # top of the hydrograph y-axis (m)

# ---------- helpers ----------

# Table rows for the current time step: [node, level, status]
def table_rows
  NODES.map do |node|
    level = node_level(node, @step)
    [node[:id], format("%.2f", level), level_status(level)]
  end
end

# Everything that must update when the time step changes
def refresh_screen
  table_rows.each_with_index { |row, i| @rows[i] = row }   # table updates from @rows
  @time_label.text = "Time: #{time_label(@step)}   (step #{@step + 1} of #{STEP_COUNT})"
  @slider.value = @step
  @map.queue_redraw_all
  @graph.queue_redraw_all
end

def go_to_step(step)
  @step = [[step, 0].max, STEP_COUNT - 1].min   # keep within 0..last step
  refresh_screen
end

# Schematic positions are 0-100; turn them into pixels for the current area size
def to_pixels(node, width, height)
  margin = 30
  [margin + node[:x] / 100.0 * (width - 2 * margin),
   margin + node[:y] / 100.0 * (height - 2 * margin)]
end

# ---------- menus (must come before the window) ----------

menu('File') {
  quit_menu_item
}
menu('View') {
  menu_item('First step') { on_clicked { go_to_step(0) } }
  menu_item('Peak (CSO1)') {
    on_clicked do
      series = node_series(find_node("CSO1"))
      go_to_step(series.index(series.max))
    end
  }
}
menu('Help') {
  about_menu_item {
    on_clicked do
      msg_box('About Network Viewer',
              "Practice tool: simulated storm event on a 6-node network.\n" \
              "Levels: OK < 2.0 m, WARNING 2.0-2.5 m, ALARM >= 2.5 m.")
    end
  }
}

# ---------- window ----------

@rows = table_rows

@window = window('Network Viewer - Storm Event', 1000, 640) {
  margined true

  horizontal_box {
    padded true

    # ===== LEFT PANEL =====
    vertical_box {
      stretchy false
      padded true

      group('Nodes') {
        table {
          text_column('Node')
          text_column('Level (m)')
          text_column('Status')
          cell_rows @rows
        }
      }

      group('Time') {
        stretchy false
        vertical_box {
          padded true
          @time_label = label("") { stretchy false }
          @slider = slider(0, STEP_COUNT - 1) {
            stretchy false
            on_changed { |s| go_to_step(s.value) }
          }
          horizontal_box {
            stretchy false
            padded true
            button('<') { on_clicked { go_to_step(@step - 1) } }
            @play_button = button('Play') {
              on_clicked do
                @playing = !@playing
                @play_button.text = @playing ? 'Pause' : 'Play'
              end
            }
            button('>') { on_clicked { go_to_step(@step + 1) } }
          }
        }
      }
    }

    # ===== RIGHT PANEL =====
    vertical_box {
      padded true

      # --- network schematic ---
      group('Network schematic') {
        @map = area {
          on_draw do |params|
            w = params[:area_width]
            h = params[:area_height]

            rectangle(0, 0, w, h) { fill r: 245, g: 246, b: 248 }   # background

            # pipes first, so nodes are drawn on top of them
            PIPES.each do |from_id, to_id|
              x1, y1 = to_pixels(find_node(from_id), w, h)
              x2, y2 = to_pixels(find_node(to_id), w, h)
              line(x1, y1, x2, y2) { stroke r: 120, g: 130, b: 145, thickness: 5 }
            end

            # nodes coloured by status
            NODES.each do |node|
              x, y  = to_pixels(node, w, h)
              level = node_level(node, @step)
              circle(x, y, 13) {
                fill status_colour(level)
                stroke r: 40, g: 40, b: 40, thickness: 1.5
              }
              text(x - 22, y + 16, 80) {
                string("#{node[:id]}\n#{format('%.2f', level)} m") {
                  font size: 11
                  color r: 30, g: 30, b: 30
                }
              }
            end

            # legend (bottom-left)
            [["OK", 1.0], ["WARNING", 2.2], ["ALARM", 2.8]].each_with_index do |(name, sample), i|
              lx = 12 + i * 95
              circle(lx + 6, h - 16, 6) { fill status_colour(sample) }
              text(lx + 16, h - 24, 80) { string(name) { font size: 10; color :black } }
            end
          end
        }
      }

      # --- hydrograph ---
      group('Hydrograph (level vs time)') {
        @graph = area {
          on_draw do |params|
            w = params[:area_width]
            h = params[:area_height]
            left, right, top, bottom = 45, 90, 12, 28
            plot_w = w - left - right
            plot_h = h - top - bottom

            # converters from data to pixels
            px = ->(step)  { left + step.to_f / (STEP_COUNT - 1) * plot_w }
            py = ->(level) { top + plot_h - level / GRAPH_MAX_LEVEL * plot_h }

            rectangle(0, 0, w, h) { fill :white }

            # horizontal grid lines + y-axis labels every 0.5 m
            (0..7).each do |i|
              level = i * 0.5
              line(left, py.(level), left + plot_w, py.(level)) { stroke r: 225, g: 225, b: 225, thickness: 1 }
              text(5, py.(level) - 8, 38) { string(format('%.1f', level)) { font size: 10; color :black } }
            end

            # x-axis labels every hour
            (0...STEP_COUNT).step(4) do |step|
              text(px.(step) - 14, top + plot_h + 6, 40) { string(time_label(step)) { font size: 10; color :black } }
            end

            # warning and alarm threshold lines
            line(left, py.(2.0), left + plot_w, py.(2.0)) { stroke r: 230, g: 150, b: 0, thickness: 1.5 }
            line(left, py.(2.5), left + plot_w, py.(2.5)) { stroke r: 200, g: 40, b: 40, thickness: 1.5 }

            # one line per node + legend on the right
            NODES.each_with_index do |node, i|
              colour = LINE_COLOURS[i]
              points = node_series(node).each_with_index.flat_map { |level, step| [px.(step), py.(level)] }
              polyline(*points) { stroke colour.merge(thickness: 2) }

              ly = top + 4 + i * 18
              line(left + plot_w + 10, ly + 7, left + plot_w + 28, ly + 7) { stroke colour.merge(thickness: 3) }
              text(left + plot_w + 32, ly, 60) { string(node[:id]) { font size: 10; color :black } }
            end

            # current time marker
            line(px.(@step), top, px.(@step), top + plot_h) { stroke r: 0, g: 0, b: 0, thickness: 1 }

            # axes
            line(left, top, left, top + plot_h) { stroke :black }
            line(left, top + plot_h, left + plot_w, top + plot_h) { stroke :black }
          end
        }
      }
    }
  }
}

# Play: move forward one step every half second; loop back at the end
Glimmer::LibUI.timer(0.5) do
  go_to_step(@step == STEP_COUNT - 1 ? 0 : @step + 1) if @playing
end

@time_label.text = "Time: #{time_label(@step)}   (step 1 of #{STEP_COUNT})"
@window.show
