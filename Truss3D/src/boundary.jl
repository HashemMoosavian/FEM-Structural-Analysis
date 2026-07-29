"""
    apply_boundary_conditions(nond, K, P, T1, T3, T4) -> (K_reduced, P_reduced)

Apply multipoint constraints (roller supports constrained to a plane or to
a line, from `T3`/`T4`) to `K` and `P`, then eliminate the degrees of
freedom belonging to fully fixed supports (`T1[:, 5] == 1`).
"""
function apply_boundary_conditions(nond, K::SparseMatrixCSC, P::Vector{Float64},
    T1::Array{Float64,2}, T3::Array{Float64,2}, T4::Array{Float64,2})

    ii = 0
    jj = 1
    kk = 1
    dof_total = length(P)

    remove_dofs = Int[]

    for i in 1:nond
        tag = T1[i, 5]

        if tag == 1  # fixed support -> remove
            push!(remove_dofs, 3i - 2, 3i - 1, 3i)
            ii += 1

        elseif tag == 2  # multipoint constraint
            if T1[i, 6] == 1  # Type-1 MPC: constrained to a plane (T3)
                qq = Int(T3[jj, 1])
                row = 3 * nond + jj - 3 * ii
                col_start = 3 * qq - 2 - 3 * ii
                K[row, col_start:col_start+2] .= T3[jj, 2:4]
                K[col_start:col_start+2, row] .= T3[jj, 2:4]
                P[row] = 0.0
                jj += 1

            elseif T1[i, 6] == 2  # Type-2 MPC: constrained to a line (T4, two planes)
                pp = Int(T4[kk, 1])
                row = 3 * nond + kk - 3 * ii
                col_start = 3 * pp - 2 - 3 * ii
                K[row, col_start:col_start+2] .= T4[kk, 5:7]
                K[col_start:col_start+2, row] .= T4[kk, 5:7]
                P[row] = 0.0
                kk += 1
            end
        end
    end

    keep_dofs = setdiff(1:dof_total, remove_dofs)
    K_mod = K[keep_dofs, keep_dofs]
    P_mod = P[keep_dofs]

    return K_mod, P_mod
end
