#settings in one place: change values here, never inside the rules. Every number says its unit
#backfalls smaller than this are ignored (m/m). 0,0 means "report every backfall"

GRADIENT_TOLERANCE = 0.0

#node types with no chamber, so floor rules do not apply to them
#CONFIRM these names against node_type values in the ICM before relying on them

NO_CHAMBER_NODE_TYPES = ['Outfall', 'Break']

#conduit_height is stored in mm; levels are in metres
MM_PER_M = 1000.0

#stops the run if a setting is impossible, instead of silently using it
def validate_config
    unless GRADIENT_TOLERANCE.is_a?(Numeric) && GRADIENT_TOLERANCE >= 0
        raise "GRADEINT_TOLERANCE must be 0 or more (m/m)"
    end

    unless NO_CHAMBER_NODE_TYPES.all? { |t| t.is_a?(String) }
        raise "NO_CHAMBER_NODE_TYPES must be a list of names"
    end 

    true
end

