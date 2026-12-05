waypointsRaw = "roygbv"
waypoints = [c for c in waypointsRaw]


function calculateDistance(programRaw; verbose = true)
    # program = [c for c in programRaw]

    pos = 1
    distance = 0

    for instruction in programRaw
        newpos = findnext(instruction, waypointsRaw, pos + 1)
        if !isnothing(newpos)
            newdistance = (newpos - pos)

        else
            newpos = findnext(instruction, waypointsRaw, 1)
            newdistance = length(waypoints) - pos + newpos
        end
        verbose && @info "Instruction: $instruction, new Pos: $newpos, distance: $newdistance"
        distance += newdistance
        pos = newpos
    end
    return distance
end

# programRaw = "rybryb"
# programRaw = "vbgyor"
programRaw = read(joinpath(@__DIR__, "program"), String)

@info "Distance travelled: $(calculateDistance(programRaw; verbose = false)) " 



function calculateDistanceToEachWaypoint(pos)
    distances = Dict{Char, Int}()
    for waypoint in waypoints
        newpos = findnext(waypoint, waypointsRaw, pos + 1)
        if !isnothing(newpos)
            newdistance = (newpos - pos)
        else
            newpos = findnext(waypoint, waypointsRaw, 1)
            newdistance = length(waypoints) - pos + newpos
        end
        distances[waypoint] = newdistance
        # @info "Distance from pos $pos to  $waypoint = $newdistance"
    end
    return distances
end


program = [c for c in programRaw]
rearrangedProgram = Char[]

while length(programRaw) > 0

    distances = calculateDistanceToEachWaypoint(1)

    # filtern nach den übriggeblibenen Instruktionen
    filter!((k) -> first(k) ∈ program, distances)

    _, maxWP = findmax(distances)
    idxMaxWP = findfirst(maxWP, programRaw)
    deleteat!(program, idxMaxWP)
    global programRaw = String(program)
    push!(rearrangedProgram, maxWP)
end

rearrangedProgramRaw = String(rearrangedProgram)

@info "Rearranged Program is $rearrangedProgramRaw with distance $(calculateDistance(rearrangedProgramRaw; verbose = false))" 

