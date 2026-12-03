using DelimitedFiles

# path = "data_example" # or 
path = "data"

data = readdlm(joinpath(@__DIR__, path), '\n', Int);

uni = unique(data)
counts = [count((_c) -> _c == uniqueNumber, data) for uniqueNumber in uni]

idx = partialsortperm(counts, 1:3; rev = true)
largestIds = uni[idx]
answerMost = prod(largestIds)


idx = partialsortperm(counts, 1:3; rev = false)
largestIds = uni[idx]
answerLeast  = prod(largestIds)

@info "Product of most common" answerMost
@info "Product of least common" answerLeast
