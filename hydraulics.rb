# Manning's equation: Q = (1/n) * A * R^(2/3) * S^(1/2)

=begin
  Q = flow (m3/s)
  n = roughness of the pipe material, concrete = 0.013
  A = cross-section area of the pipe = Math::PI * D^2/4
  R = hydraulic radius; for a full circular pipe it is D/4
  S = slope of the pipe e.g. 0.005, which means it drops 1m every 200m
=end

def pipe_area(diameter:)
  Math::PI * (diameter**2) / 4
end

def pipe_full_flow(diameter:, slope:, n: 0.013)
  area = pipe_area(diameter: diameter)
  radius = diameter / 4
  (1 / n) * area * radius**(2.0 / 3) * slope**(1.0 / 2)
end

def level_status(level)
  if level >= 2.5
    "ALARM"
  elsif level >= 2.0
    "WARNING"
  else
    "OK"
  end
end
# Colour for each status, as red/green/blue values (0-255)
def status_colour(level)
  if level >= 2.5
    { r: 200, g: 40, b: 40 }    # red
  elsif level >= 2.0
    { r: 230, g: 150, b: 0 }    # amber
  else
    { r: 46, g: 160, b: 67 }    # green
  end
end
