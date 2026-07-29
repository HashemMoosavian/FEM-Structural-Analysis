"""
    assemble_stiffness_mass(T1, T2, nomb, nond, s2, density)

Assemble the global stiffness matrix `K` and consistent mass matrix `M0`
for a 3D pin-jointed truss, plus per-member geometry (`A`, direction
cosines `c`, `s`, `m`, and length `L`).

`K` and `M0` are sized `(3*nond + s2) x (3*nond + s2)`; the trailing `s2`
rows/columns are reserved for multipoint-constraint equations added later
in [`apply_boundary_conditions`](@ref).
"""
function assemble_stiffness_mass(T1, T2, nomb, nond, s2, density)
    ndof = 3 * nond + s2
    K = spzeros(ndof, ndof)
    M0 = spzeros(ndof, ndof)

    A = zeros(nomb)
    c = zeros(nomb)
    s = zeros(nomb)
    m = zeros(nomb)
    L = zeros(nomb)

    for i in 1:nomb
        n1 = Int(T2[i, 2])
        n2 = Int(T2[i, 3])

        x1, y1, z1 = T1[n1, 2:4]
        x2, y2, z2 = T1[n2, 2:4]

        dx = x2 - x1
        dy = y2 - y1
        dz = z2 - z1

        L[i] = sqrt(dx^2 + dy^2 + dz^2)
        c[i] = dx / L[i]
        s[i] = dy / L[i]
        m[i] = dz / L[i]
        A[i] = T2[i, 4]

        EA_L = A[i] * T2[i, 5] / L[i]
        rhoAL_6 = density * A[i] * L[i] / 6

        cx = c[i]
        sy = s[i]
        mz = m[i]

        k = EA_L * [
            cx^2     cx*sy    mz*cx   -cx^2    -cx*sy   -mz*cx
            cx*sy    sy^2     mz*sy   -cx*sy   -sy^2    -mz*sy
            mz*cx    mz*sy    mz^2    -mz*cx   -mz*sy   -mz^2
            -cx^2    -cx*sy   -mz*cx   cx^2     cx*sy    mz*cx
            -cx*sy   -sy^2    -mz*sy   cx*sy    sy^2     mz*sy
            -mz*cx   -mz*sy   -mz^2    mz*cx    mz*sy    mz^2
        ]

        m0 = rhoAL_6 * [
            2 0 0 1 0 0
            0 2 0 0 1 0
            0 0 2 0 0 1
            1 0 0 2 0 0
            0 1 0 0 2 0
            0 0 1 0 0 2
        ]

        dofs1 = 3 * (n1 - 1) .+ (1:3)
        dofs2 = 3 * (n2 - 1) .+ (1:3)
        dofs = vcat(dofs1, dofs2)

        for r in 1:6, col in 1:6
            K[dofs[r], dofs[col]] += k[r, col]
            M0[dofs[r], dofs[col]] += m0[r, col]
        end
    end

    return M0, K, A, c, s, m, L
end
