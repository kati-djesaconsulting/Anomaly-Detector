require 'glimmer-dsl-libui'
require_relative 'hydraulics'
include Glimmer

@level = 1.2
MAX_LEVEL = 3.0   # chamber depth in metres

# Turns a level in metres into a 0-100 percentage for the bar
def level_percent(level)
  [(level / MAX_LEVEL * 100).round, 100].min
end

window('Network Monitor', 360, 220) {
  margined true

  vertical_box {
    padded true

    group('CSO Chamber 1') {
      stretchy false
      vertical_box {
        padded true
        @level_label  = label("Level: #{@level} m") { stretchy false }
        @level_bar    = progress_bar { value level_percent(@level) }
        @status_label = label("Status: #{level_status(@level)}") { stretchy false }
      }
    }

    horizontal_box {
      stretchy false
      padded true

      button('Add rain') {
        on_clicked do
          @level = (@level + 0.3).round(1)
          @level_label.text  = "Level: #{@level} m"
          @level_bar.value   = level_percent(@level)
          @status_label.text = "Status: #{level_status(@level)}"
        end
      }

      button('Drain') {
        on_clicked do
          @level = [(@level - 0.3).round(1), 0].max
          @level_label.text  = "Level: #{@level} m"
          @level_bar.value   = level_percent(@level)
          @status_label.text = "Status: #{level_status(@level)}"
        end
      }
    }
  }
}.show
