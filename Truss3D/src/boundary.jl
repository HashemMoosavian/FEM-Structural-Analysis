"""
    constraint_matrix(nond, T1, T3, T4) -> C

Rows of linear constraints `C * u = 0` on the nodal displacements `u`
(length `3*nond`) from roller supports (`T1[:, 5] == 2`):

  - `R2 == 1`, node moves in a plane with normal `(a, b, c)` (row of `T3`):
    one constraint, `a*ux + b*uy + c*uz = 0`;
  - `R2 == 2`, node moves along the line where two planes meet (row of `T4`):
    two constraints, one per plane normal `(a, b, c)` and `(a', b', c')`.

Rows of `T3` and `T4` are matched to nodes by their node number (first column).
"""
function constraint_matrix(nond, T1, T3, T4)
    rows = Vector{Vector{Float64}}()
    for i in 1:nond
        T1[i, 5] == 2 || continue
        dofs = 3*i-2:3*i
        if T1[i, 6] == 1
            r = findfirst(==(i), Int.(T3[:, 1]))
            r === nothing && error("Node $i is a plane roller (R2 = 1) but has no row in the plane-constraint table")
            row = zeros(3 * nond)
            row[dofs] .= T3[r, 2:4]
            push!(rows, row)
        elseif T1[i, 6] == 2
            r = findfirst(==(i), Int.(T4[:, 1]))
            r === nothing && error("Node $i is a line roller (R2 = 2) but has no row in the line-constraint table")
            for cols in (2:4, 5:7)
                row = zeros(3 * nond)
                row[dofs] .= T4[r, cols]
                push!(rows, row)
            end
        else
            error("Node $i has R = 2 but R2 = $(T1[i, 6]); expected 1 (plane) or 2 (line)")
        end
    end
    isempty(rows) && return zeros(0, 3 * nond)
    return permutedims(reduce(hcat, rows))
end

"""
    reduction_basis(nond, T1, T3, T4) -> (free_dofs, B)

Degrees of freedom that remain after removing fixed supports
(`T1[:, 5] == 1`), and a matrix `B` whose columns span the displacements
allowed by the roller constraints, so that `u[free_dofs] = B * q`.
Without roller supports `B` is the identity.
"""
function reduction_basis(nond, T1, T3, T4)
    fixed = [d for i in 1:nond if T1[i, 5] == 1 for d in 3*i-2:3*i]
    free_dofs = setdiff(1:3*nond, fixed)
    C = constraint_matrix(nond, T1, T3, T4)[:, free_dofs]
    B = size(C, 1) == 0 ? Matrix{Float64}(I, length(free_dofs), length(free_dofs)) : nullspace(C)
    return free_dofs, B
end

"""
    apply_boundary_conditions(nond, K, P, T1, T3, T4) -> (K_reduced, P_reduced, free_dofs, B)

Remove the degrees of freedom of fixed supports and project `K` and `P` onto
the displacements allowed by roller supports (see [`reduction_basis`](@ref)):
`K_reduced = B' * K[free, free] * B`, `P_reduced = B' * P[free]`.
Recover the displacements with `u[free_dofs] = B * (K_reduced \\ P_reduced)`.
"""
function apply_boundary_conditions(nond, K, P, T1, T3, T4)
    free_dofs, B = reduction_basis(nond, T1, T3, T4)
    Kf = Matrix(K[free_dofs, free_dofs])
    K_reduced = Symmetric(B' * Kf * B)
    P_reduced = B' * P[free_dofs]
    return K_reduced, P_reduced, free_dofs, B
end
