require 'glimmer-dsl-libui'
require_relative 'hydraulics'
include Glimmer

@level = 1.2
MAX_LEVEL = 3.0   # chamber depth in metres

# Turns a level in metres into a 0-100 percentage for the bar
def level_percent(level)
  [(level / MAX_LEVEL * 100).round, 100].min
end

# Updates everything on screen from @level.
# Both buttons call this, so there is only one place to change.
def refresh_screen
  @level_label.text = "Level: #{@level} m"
  @level_bar.value  = level_percent(@level)
  @banner.queue_redraw_all   # repaint the coloured banner
end

window('Network Monitor', 380, 300) {
  margined true

  vertical_box {
    padded true

    group('CSO Chamber 1') {
      vertical_box {
        padded true

        @level_label = label("Level: #{@level} m") { stretchy false }
        @level_bar   = progress_bar { stretchy false; value level_percent(@level) }

        # Coloured status banner: on_draw runs every time it is repainted
        @banner = area {
          on_draw do |area_draw_params|
            rectangle(0, 0, area_draw_params[:area_width], area_draw_params[:area_height]) {
              fill status_colour(@level)
            }
            text(12, 10, area_draw_params[:area_width] - 24) {
              string("STATUS: #{level_status(@level)}") {
                font size: 18, weight: :bold
                color :white
              }
            }
          end
        }
      }
    }

    horizontal_box {
      stretchy false
      padded true

      button('Add rain') {
        on_clicked do
          @level = (@level + 0.3).round(1)
          refresh_screen
        end
      }

      button('Drain') {
        on_clicked do
          @level = [(@level - 0.3).round(1), 0].max
          refresh_screen
        end
      }
    }
  }
}.show
