"""
    assemble_stiffness(mesh, mat) -> SparseMatrixCSC

Global stiffness matrix; degrees of freedom are ordered (ux1, uy1, ux2, uy2, …).
"""
function assemble_stiffness(mesh::PlateMesh, mat::Material)
    D = plane_stress_D(mat)
    ne = size(mesh.elems, 2)
    I = Vector{Int}(undef, 144ne)
    J = Vector{Int}(undef, 144ne)
    V = Vector{Float64}(undef, 144ne)
    k = 0
    dofs = zeros(Int, 12)
    for e in 1:ne
        conn = view(mesh.elems, :, e)
        Ke = t6_stiffness(mesh.nodes[:, conn], D, mat.thickness)
        for a in 1:6
            dofs[2a-1] = 2conn[a] - 1
            dofs[2a] = 2conn[a]
        end
        for c in 1:12, r in 1:12
            k += 1
            I[k] = dofs[r]
            J[k] = dofs[c]
            V[k] = Ke[r, c]
        end
    end
    n = 2size(mesh.nodes, 2)
    return sparse(I, J, V, n, n)
end

"""
    solve_dirichlet(K, fixed_dofs, fixed_values) -> (u, reactions)

Solve `K u = f` with no external forces on free degrees of freedom and
prescribed displacements on `fixed_dofs`. Returns the full displacement vector
and the reaction forces `K u` (nonzero only on prescribed dofs).
"""
function solve_dirichlet(K::SparseMatrixCSC, fixed_dofs::Vector{Int}, fixed_values::Vector{Float64})
    n = size(K, 1)
    u = zeros(n)
    u[fixed_dofs] .= fixed_values
    isfixed = falses(n)
    isfixed[fixed_dofs] .= true
    free = findall(.!isfixed)
    rhs = -(K[free, fixed_dofs] * fixed_values)
    u[free] .= cholesky(Symmetric(K[free, free])) \ rhs
    return u, K * u
end

"""
    nodal_stress(mesh, mat, u) -> 3 × nnode matrix

Stresses (σxx, σyy, σxy) at the nodes: evaluated at each node of each element
and averaged over the elements sharing the node.
"""
function nodal_stress(mesh::PlateMesh, mat::Material, u::Vector{Float64})
    D = plane_stress_D(mat)
    nn = size(mesh.nodes, 2)
    S = zeros(3, nn)
    count = zeros(Int, nn)
    for e in 1:size(mesh.elems, 2)
        conn = mesh.elems[:, e]
        xe = mesh.nodes[:, conn]
        ue = vec(permutedims(hcat(u[2conn.-1], u[2conn])))
        for (a, (ξ, η)) in enumerate(T6_NODES)
            B, _ = t6_B(xe, ξ, η)
            S[:, conn[a]] .+= D * (B * ue)
            count[conn[a]] += 1
        end
    end
    return S ./ permutedims(count)
end

"""
    boundary_averages(mesh, u, reactions) -> (σ̄, ε̄)

Plate-averaged stress and strain (2×2 tensors) over the whole rectangle
`W × H`, holes included, from boundary data only (Hill's averaging theorems):

  - `σ̄ = (1 / (W H t)) Σ R ⊗ x` over the nodes with reactions `R`
    (equivalent to `(1/A) ∫ t ⊗ x ds` for traction-free holes);
  - `ε̄ = (1 / (W H)) ∫ sym(u ⊗ n) ds` over the outer edges only.
"""
function boundary_averages(mesh::PlateMesh, u::Vector{Float64}, reactions::Vector{Float64}, t::Float64)
    A = mesh.W * mesh.H
    σ = zeros(2, 2)
    for i in 1:size(mesh.nodes, 2)
        R = (reactions[2i-1], reactions[2i])
        (R[1] == 0 && R[2] == 0) && continue
        x = (mesh.nodes[1, i], mesh.nodes[2, i])
        for a in 1:2, b in 1:2
            σ[a, b] += R[a] * x[b]
        end
    end
    σ ./= A * t
    σ = (σ + σ') / 2

    # ∫ u ⊗ n ds with 3-point Gauss on each quadratic edge (nodes: end, end, middle)
    gp = (-sqrt(3 / 5), 0.0, sqrt(3 / 5))
    gw = (5 / 9, 8 / 9, 5 / 9)
    G = zeros(2, 2)
    for e in eachcol(mesh.outer_edges)
        x1, x2, xm = mesh.nodes[:, e[1]], mesh.nodes[:, e[2]], mesh.nodes[:, e[3]]
        u1, u2, um = [u[2e[1]-1], u[2e[1]]], [u[2e[2]-1], u[2e[2]]], [u[2e[3]-1], u[2e[3]]]
        mid = (x1 + x2) / 2
        # outward normal of the outer rectangle at this edge
        n = abs(mid[1] + mesh.W / 2) < 1e-9 * mesh.W ? [-1.0, 0.0] :
            abs(mid[1] - mesh.W / 2) < 1e-9 * mesh.W ? [1.0, 0.0] :
            abs(mid[2] + mesh.H / 2) < 1e-9 * mesh.H ? [0.0, -1.0] : [0.0, 1.0]
        len = norm(x2 - x1)
        for (s, w) in zip(gp, gw)
            N1, N2, Nm = s * (s - 1) / 2, s * (s + 1) / 2, 1 - s^2
            us = N1 * u1 + N2 * u2 + Nm * um
            G .+= (us * n') .* (w * len / 2)
        end
    end
    ε = (G + G') ./ (2A)
    return σ, ε
end
