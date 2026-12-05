using Plots

# Some Visualization 
function plotPattern(_data::Matrix; pattern::Union{Nothing, Vector{Tuple{Int64, Int64}}, Vector{Vector{Tuple{Int64, Int64}}}} = nothing)
    if isnothing(pattern)
        return heatmap(_data; aspect_ratio = :equal)
    end
    if eltype(pattern) <: Tuple
        data = zero(_data)
        for (i, j) in pattern
            data[i, j] = 1
        end
        return heatmap(data; aspect_ratio = :equal)
    else
        subplots = []
        for _pattern in pattern
            data = zero(_data)
            for (i, j) in _pattern
                data[i, j] = 1
            end
            push!(subplots, heatmap(copy(data); aspect_ratio = :equal, colorbar = nothing ))
        end
        gridRatio = (Int(ceil(length(subplots) / 2)), 2)
        # size = (Int(ceil(length(subplots) / 2)*400), Int(2*400))
        return plot(subplots...; size = (800, 1600), layout = grid(gridRatio...))
    end
end


# file = joinpath("examples_task_1", "input_ex30.txt")
# file = joinpath("examples_task_2", "input_ex196_1.txt")

file = "input_task.txt"

includeRotations = true

input = read(joinpath(@__DIR__, file), String)
rows = countlines(IOBuffer(input))
cols = findfirst('\n', input)::Int - 1

@assert rows == cols


data = zeros(Bool, (rows, cols))
for (i, line) in enumerate(eachline(IOBuffer(input)))
    for (j, c) in enumerate(line)
        data[i, j] = c == '#'
    end
end
data
plt = plotPattern(data)
display(plt)

nPatterns = 0
patterns = Vector{Tuple{Int64, Int64}}[]
# Start links oben und gehe weiter

rauten = Vector{Tuple{Int64, Int64}}[]

        # This is terrible, there should be a way to drastically reduce the number of evaluations 
for i in 1:rows, j in 1:cols
    for k in (i + 1):rows, l in (j + 1):cols
        #=
        i,j  ...  i,l
        ...  ...  ... 
        k,j  ...  k,l  
        =#
        if data[i, j] && data[i, l] && data[k, j] && data[k, l] && k - i == l - j
            @info "Found at ($i,$j), ($i,$l), ($k,$j), ($k,$l)"
            push!(patterns, [(i, j), (i, l), (k, j), (k, l)])
            global nPatterns += 1
        end

    end
    if includeRotations
        for a in 1:rows, b in 1:cols
            p1 = (i, j)
            p2 = (i + a, j + b)
            p3 = (i - b, j + a)
            p4 = (i + a - b, j + b + a)

            if (p2[1] ∈ 1:rows) && (p2[2] ∈ 1:cols) &&
                    (p3[1] ∈ 1:rows) && (p3[2] ∈ 1:cols) &&
                    (p4[1] ∈ 1:rows) && (p4[2] ∈ 1:cols)
                push!(rauten, [p1, p2, p3, p4])

                if data[p1...] && data[p2...] && data[p3...] && data[p4...]
                    @info "Found rotated at at $p1, $p2, $p3, $p4"
                    push!(patterns, [p1, p2, p3, p4])
                    global nPatterns += 1
                end
            end


        end
    end

end

@info "Baum Patterns gefunden: $nPatterns"
if nPatterns < 20
    plt = plotPattern(data; pattern = patterns)
    display(plt)
end
plotPattern(data; pattern = patterns[1:20])
