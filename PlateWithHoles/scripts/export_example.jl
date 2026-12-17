# Export one example (mesh + nodal stress under uniaxial_x) for plotting:
#   julia --project=. scripts/export_example.jl   ->  data/example_*.csv
using PlateWithHoles, DelimitedFiles
holes = [Hole(-0.12, 0.10, 0.05), Hole(0.10, 0.12, 0.035), Hole(0.02, -0.12, 0.045),
         Hole(-0.20, -0.18, 0.025), Hole(0.22, -0.05, 0.03)]
mat = Material(1.0, 0.3)
m = mesh_plate(1.0, 1.0, holes; n_circ = 48, h_far = 0.05)
r = run_load_case(m, mat, :uniaxial_x)
S = nodal_stress(m, mat, r.u)
dir = joinpath(@__DIR__, "..", "data"); mkpath(dir)
writedlm(joinpath(dir, "example_nodes.csv"), hcat(m.nodes', S' ./ r.σ.xx), ',')
writedlm(joinpath(dir, "example_elems.csv"), m.elems' .- 1, ',')
println("nodes: ", size(m.nodes, 2), "  elements: ", size(m.elems, 2), "  σ̄xx = ", r.σ.xx)
