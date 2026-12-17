module TrussFEA

using LinearAlgebra
using SparseArrays

include("io.jl")
include("stiffness.jl")
include("loads.jl")
include("boundary.jl")
include("analysis.jl")
include("static.jl")

export parse_truss_file,
    assemble_stiffness_mass,
    nodal_load_vector,
    evaluate_load_vector,
    constraint_matrix,
    reduction_basis,
    apply_boundary_conditions,
    modal_analysis,
    static_analysis

end # module TrussFEA
