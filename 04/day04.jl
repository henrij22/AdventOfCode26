using LinearAlgebra

# Der meiste Code ist für die Kombinatorik, um die Sequenzen herauszubekommen
# Das ist allerdings gar nicht notwenig,  insbseondere bei Part 2 ist die Anzahl
# an Mägöochkeiten so groß, dass sie nicht mal mehr in einen Integer passen, daher
# determineSequence auf false setzen für Part 2 mit dem Augabeninput, kleinere Inputs
# funktionieren ohne probleme. Die Kombinatorik sollte einigermaßen flott sein.

# file = "input_ex_1.txt"
file = "input_ex_2.txt"
# file = "input_task.txt"
inputFile = read(joinpath(@__DIR__, file), String)

# Was soll gemacht werden, task2 entfernt '\n'
determineSequence = true
task2 = true  # remove '\n'

# Get rid of '\n'
if task2
    idx = findall('\n', inputFile)
    inputFileVector = [c for c in inputFile]
    deleteat!(inputFileVector, idx)
    global inputFile = String(inputFileVector)
end

const possibleCharacters = ['r', 'o', 'y', 'g', 'b', 'v']
const nPossibilities = length(possibleCharacters)

# Combinatorics for possible Sequences via Dynamic Dispatch Recursion
getCombination(::Int, ::Val{0}) = nothing

function getCombination(i::Int, ::Val{1})
    i2 = (i % nPossibilities)
    i2 = i2 != 0 ? i2 : 6
    return possibleCharacters[i2]
end

function getCombination(i::Int, ::Val{2})
    i1 = Int(ceil(i / nPossibilities))
    i2 = (i % nPossibilities)
    i2 = i2 != 0 ? i2 : 6
    return (getCombination(i1, Val(1)), getCombination(i2, Val(1)))
end

function getCombination(i::Int, ::Val{N}) where {N}
    i3 = Int(ceil(i / (nPossibilities^(N - 1))))
    return (getCombination(i, Val(N - 1))..., getCombination(i3, Val(1)))
end


function isSameAsInputs(str, inputs, n::Int)
    sizeInputs = length(inputs)
    sizeStr = length(str)

    for m in 1:n, (i, s) in enumerate(str)
        idx = i + (m - 1) * sizeStr

        idx > sizeInputs && continue
        ĩ = inputs[idx]

        s == ĩ && continue # no magic  key
        ĩ == '?' && continue

        return false
    end
    return true
end

function admissableInput!(base, choice, magicKeys)
    for (c, m) in enumerate(magicKeys)
        @inbounds base[m] = choice[c]
    end
    return base
end


function minSequence(input::String)::Tuple{Int, Vector{Char}}
    inputs = collect(input)

    function isSolvableWith(i)
        isnothing(findfirst(s -> s != '?', inputs)) && return true

        for k in 1:Int(floor(length(input) / i))
            idx = k:i:length(inputs)
            checkarray = inputs[idx]
            j = findfirst(s -> s != '?', checkarray)
            isnothing(j) && continue
            jC = checkarray[j]
            !all(x -> x == jC || x == '?', checkarray) && return false
        end

        return true
    end


    for i in 1:length(input)
        # Check solvability with sequence of size
        !isSolvableWith(i) && continue
        !determineSequence && return (i, Char[])

        magicKeys = findall('?', input[1:i])

        for choice in (isempty(magicKeys) ? [nothing] : (1:(nPossibilities^length(magicKeys))))
            base = collect(input[1:i])

            combination = isempty(magicKeys) ? nothing : getCombination(choice, Val(length(magicKeys)))
            sequence = admissableInput!(base, combination, magicKeys)

            r = Int(ceil(length(inputs) / i))
            if isSameAsInputs(sequence, inputs, r)
                return i, sequence
            end
        end
    end
    error("Nothing found")
end

totalNumberOfInstructions = 0
for (i, line) in enumerate(eachline(IOBuffer(inputFile)))
    nI, instructions = minSequence(line)
    global totalNumberOfInstructions += nI
    @info "$i Sequence $(!determineSequence ? "" : line) needs $(nI) instructions, e.g. $instructions"

end
println("")
@info "Total instructions: $totalNumberOfInstructions"


# using BenchmarkTools
# @benchmark minSequence("??bg?v????v?g")
