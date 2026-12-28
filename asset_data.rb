# Test network with deliberate data problems.
# Levels in metres above datum; conduit_height in millimetres.

NODES = [
  { node_id: "MH01", ground_level: 52.40, chamber_floor: 50.10, x: 10, y: 20 },
  { node_id: "MH02", ground_level: 51.80, chamber_floor: 49.60, x: 35, y: 25 },
  { node_id: "MH03", ground_level: nil,   chamber_floor: 49.90, x: 30, y: 75 },  # problem: missing ground level
  { node_id: "MH04", ground_level: 50.90, chamber_floor: 51.20, x: 55, y: 45 },  # problem: floor above ground
  { node_id: "CSO1", ground_level: 50.20, chamber_floor: 47.80, x: 75, y: 50 },
  { node_id: "OUT1", node_type: "Outfall", ground_level: 49.50, chamber_floor: 47.00, x: 92, y: 65 },
  { node_id: "PS01", ground_level: 50.00, chamber_floor: 46.50, x: 80, y: 85}, #only a pump connects to it
  {node_id: "MH05", ground_level: 51.00, chamber_floor: 49.00, x: 15, y: 90} #problem: nothing connects to it

]

CONDUITS = [
  { id: "MH01.1", us_node_id: "MH01", ds_node_id: "MH02", us_invert: 50.10, ds_invert: 49.70, conduit_length: 40.0, conduit_height: 300 },
  { id: "MH02.1", us_node_id: "MH02", ds_node_id: "MH04", us_invert: 49.60, ds_invert: 49.80, conduit_length: 35.0, conduit_height: 300 },  # problem: backfall
  { id: "MH03.1", us_node_id: "MH03", ds_node_id: "MH04", us_invert: 49.90, ds_invert: 49.70, conduit_length: 0.0,  conduit_height: 225 },  # problem: zero length
  { id: "MH04.1", us_node_id: "MH04", ds_node_id: "CSO1", us_invert: 51.20, ds_invert: 47.60, conduit_length: 60.0, conduit_height: 450 },  # problem: below CSO1 floor
  { id: "CSO1.1", us_node_id: "CSO1", ds_node_id: "OUT1", us_invert: 47.80, ds_invert: 47.10, conduit_length: 50.0, conduit_height: nil }   # problem: missing height
]
#is the pipe below the floor
#dhedk which manhole does the pipe flow into
#what is that manhole's floor
#is the pipe lower than the floor

#pumps are links too, they have no inverts or pipe sizes, so the conduit rules skip them
PUMPS = [{id: "CSO1.2", us_node_id: "CS01", ds_node_id: "PS01"}]

#every link of every type, like ICM's '_links' category
LINKS = CONDUITS + PUMPS

