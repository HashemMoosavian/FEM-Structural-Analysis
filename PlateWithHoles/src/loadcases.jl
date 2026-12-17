"""
Load cases, all applied through prescribed edge displacements with strain
amplitude `ε` (infinitesimal deformation, so results scale linearly with `ε`):

  - `:uniaxial_x` – left edge `ux = 0`, right edge `ux = ε W`, top and bottom
    free (one node on the left edge also has `uy = 0` against rigid motion);
  - `:uniaxial_y` – bottom edge `uy = 0`, top edge `uy = ε H`, sides free;
  - `:biaxial`    – rollers on all edges: `ux = 0` left, `ux = ε W` right,
    `uy = 0` bottom, `uy = ε H` top;
  - `:simple_shear` – every outer-edge node follows `u = (ε (y + H/2), 0)`,
    i.e. engineering shear strain `γ = ε`.

For a plate without holes these give a uniform stress state equal to the
exact elasticity solution: `σxx = E ε`, `σxx = σyy = E ε / (1 - ν)`, and
`σxy = G γ`, respectively.
"""
const LOAD_CASES = (:uniaxial_x, :uniaxial_y, :biaxial, :simple_shear)

function _nearest(mesh, nodes, coord, value)
    nodes[argmin(abs.(mesh.nodes[coord, nodes] .- value))]
end

function _prescribed(mesh::PlateMesh, case::Symbol, ε::Float64)
    W, H = mesh.W, mesh.H
    dofs = Int[]
    vals = Float64[]
    put!(node, dir, val) = (push!(dofs, 2node - 2 + dir); push!(vals, val))
    if case === :uniaxial_x
        foreach(i -> put!(i, 1, 0.0), mesh.left)
        foreach(i -> put!(i, 1, ε * W), mesh.right)
        put!(_nearest(mesh, mesh.left, 2, 0.0), 2, 0.0)
    elseif case === :uniaxial_y
        foreach(i -> put!(i, 2, 0.0), mesh.bottom)
        foreach(i -> put!(i, 2, ε * H), mesh.top)
        put!(_nearest(mesh, mesh.bottom, 1, 0.0), 1, 0.0)
    elseif case === :biaxial
        foreach(i -> put!(i, 1, 0.0), mesh.left)
        foreach(i -> put!(i, 1, ε * W), mesh.right)
        foreach(i -> put!(i, 2, 0.0), mesh.bottom)
        foreach(i -> put!(i, 2, ε * H), mesh.top)
    elseif case === :simple_shear
        for i in unique(vcat(mesh.left, mesh.right, mesh.bottom, mesh.top))
            put!(i, 1, ε * (mesh.nodes[2, i] + H / 2))
            put!(i, 2, 0.0)
        end
    else
        error("unknown load case $case; expected one of $LOAD_CASES")
    end
    # a corner belongs to two edges: keep each dof once (values agree there)
    keep = unique(i -> dofs[i], eachindex(dofs))
    return dofs[keep], vals[keep]
end

"""
    run_load_case(mesh, mat, case; ε = 1e-3, K = assemble_stiffness(mesh, mat))

Solve one load case and return a named tuple with the plate-averaged stress
`σ = (xx, yy, xy)` and strain `ε = (xx, yy, xy)` (tensor shear component;
engineering shear strain is `2 ε.xy`), plus the displacement and reaction
vectors.
"""
function run_load_case(mesh::PlateMesh, mat::Material, case::Symbol; ε = 1e-3,
                       K = assemble_stiffness(mesh, mat))
    dofs, vals = _prescribed(mesh, case, Float64(ε))
    u, R = solve_dirichlet(K, dofs, vals)
    σ̄, ε̄ = boundary_averages(mesh, u, R, mat.thickness)
    return (case = case,
            σ = (xx = σ̄[1, 1], yy = σ̄[2, 2], xy = σ̄[1, 2]),
            ε = (xx = ε̄[1, 1], yy = ε̄[2, 2], xy = ε̄[1, 2]),
            u = u, reactions = R)
end

"""
    run_all_load_cases(mesh, mat; ε = 1e-3, cases = LOAD_CASES)

Run every load case on the same mesh, assembling the stiffness matrix once.
"""
function run_all_load_cases(mesh::PlateMesh, mat::Material; ε = 1e-3, cases = LOAD_CASES)
    K = assemble_stiffness(mesh, mat)
    return [run_load_case(mesh, mat, c; ε = ε, K = K) for c in cases]
end
