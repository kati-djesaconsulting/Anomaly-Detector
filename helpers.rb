#small shared helpers used by the rules

#a value the rules can use: not blank, and not NaN or Infinity
def usable?(value)
    return false if value.nil?
    return value.finite? if value.is_a?(Float)
    true
end

#pipe sizes are in mm; levels are in metres 
def mm_to_m(mm)
    mm / MM_PER_M
end

#true when the node is a type that has no chamber (e.g. an outfall)
def no_chamber?(node)
    NO_CHAMBER_NODE_TYPES.include?(node[:node_type])
end

