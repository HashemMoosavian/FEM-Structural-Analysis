"""
    PlateWithHoles

Linear-elastic, plane-stress finite element analysis of a rectangular plate with
circular holes, for generating effective stress–strain data under uniaxial,
biaxial and simple-shear loading.

Pipeline: `Hole`s → [`mesh_plate`](@ref) (Gmsh, 6-node triangles) →
[`run_load_case`](@ref) (sparse solve) → plate-averaged stress and strain.
"""
module PlateWithHoles

using LinearAlgebra
using SparseArrays
using Random
using Gmsh: gmsh

include("geometry.jl")
include("mesh.jl")
include("element.jl")
include("solver.jl")
include("loadcases.jl")
include("theory.jl")
include("sampling.jl")

export Hole, Material, PlateMesh,
    porosity, random_holes, valid_layout,
    mesh_plate,
    assemble_stiffness, solve_dirichlet,
    LOAD_CASES, run_load_case, run_all_load_cases,
    nodal_stress,
    kirsch_stress, dilute_effective_moduli, plane_stress_moduli,
    simulate_sample, generate_dataset

end # module
