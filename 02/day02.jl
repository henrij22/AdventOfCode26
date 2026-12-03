waypointsRaw = "roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv"
waypoints = [c for c in waypointsRaw]

# programRaw = "vbgyor"

path = "program"
programRaw = read(joinpath(@__DIR__, path), String)

program = [c for c in programRaw]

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
    @info "Instruction: $instruction, new Pos: $newpos, distance: $newdistance"
    global distance += newdistance
    global pos = newpos
end
distance
