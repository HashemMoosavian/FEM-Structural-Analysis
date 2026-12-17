using Pkg
Pkg.activate(joinpath(@__DIR__, "..", ".."))

using TrussFEA

data_file = joinpath(@__DIR__, "data", "72_bar_truss_static_load.txt")
result = TrussFEA.static_analysis(data_file)

println("Node displacements (m):")
for (i, u) in enumerate(result.node_displacement)
    ux, uy, uz = u
    mag = sqrt(ux^2 + uy^2 + uz^2)
    println("  Node $i: ux=$(round(ux, digits=6)), uy=$(round(uy, digits=6)), uz=$(round(uz, digits=6))  |  |u|=$(round(mag, digits=6))")
end

imax = argmax(abs.(result.member_force))
println()
println("Largest axial force: member $imax, N = $(round(result.member_force[imax], digits=1)) N, ",
        "stress = $(round(result.member_stress[imax] / 1e6, digits=2)) MPa (positive = tension)")
println("Sum of support reactions (N): ", round.(sum(result.reactions), digits=2))
