# Simulated storm data for a small sewer network.
# Plain Ruby, no UI, so it can be tested like hydraulics.rb.

STEP_MINUTES = 15
STEP_COUNT   = 25          # 25 steps x 15 min = 00:00 to 06:00

# Each node (manhole/chamber) has a position on the schematic (0-100 across, 0-100 down)
# and how high its level rises in the storm (peak_rise, in metres).
NODES = [
  { id: "MH01", x: 8,  y: 20, peak_rise: 1.0 },
  { id: "MH02", x: 28, y: 30, peak_rise: 1.4 },
  { id: "MH03", x: 30, y: 75, peak_rise: 1.2 },
  { id: "MH04", x: 52, y: 45, peak_rise: 1.8 },
  { id: "CSO1", x: 74, y: 50, peak_rise: 2.2 },
  { id: "OUT1", x: 94, y: 62, peak_rise: 1.6 }
]

# Pipes connect an upstream node to a downstream node
PIPES = [
  ["MH01", "MH02"],
  ["MH02", "MH04"],
  ["MH03", "MH04"],
  ["MH04", "CSO1"],
  ["CSO1", "OUT1"]
]

BASE_LEVEL = 0.6   # dry-weather level (m)

# Turns a step number into a clock time, e.g. 5 -> "01:15"
def time_label(step)
  minutes = step * STEP_MINUTES
  format("%02d:%02d", minutes / 60, minutes % 60)
end

def find_node(id)
  NODES.find { |node| node[:id] == id }
end

# Level at a node for a time step.
# The storm peak arrives later the further downstream (further right) the node is.
def node_level(node, step)
  peak_step = 8 + node[:x] / 20.0
  spread    = 4.0
  rise = node[:peak_rise] * Math.exp(-((step - peak_step) / spread)**2)
  (BASE_LEVEL + rise).round(2)
end

# All levels for one node across the whole storm (used for the hydrograph)
def node_series(node)
  (0...STEP_COUNT).map { |step| node_level(node, step) }
end
