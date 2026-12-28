#checks that the script is looking at exactly the network the user asked to
#returns a list of problems; an empty list means the target is confirmed

def check_target(model_object, net, expected)
    problems = []

    if expected[:network_name] && model_object.name != expected[:network_name]
        problems << "Network name is '#{model_object.name}', expected '#{expected[:network_name]}"
    end

    if expected[:scenario] && net.current_scenario != expected[:scenario]
        problems << "Scenario is '#{net.current_scenario}', expected '#{expected[:scenario]}'"
    end

    #the local copy should be the latest committed version, or the scan describes an old model
    if model_object.current_commit_id != model_object.latest_commit_id
        problems << "Local copy is commit #{model_object.current_commit_id} but the latest is #{model_object.latest_commit_id}"
    end

    problems
end

