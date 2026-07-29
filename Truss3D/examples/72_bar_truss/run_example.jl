using Pkg
Pkg.activate(joinpath(@__DIR__, "..", ".."))

using TrussFEA

data_file = joinpath(@__DIR__, "data", "72_bar_truss.txt")
result = TrussFEA.modal_analysis(data_file)

println("Natural frequencies (Hz):")
for (i, f) in enumerate(result.frequencies_hz)
    println("  Mode $i: $(round(f, digits=4)) Hz")
end

println()
println("Total structural mass: $(round(result.total_mass, digits=2)) kg")
