"""
    static_analysis(path; density = 2770.0)

Solve the linear-static equilibrium problem `K * U = P` for a 3D
pin-jointed truss described by the input file at `path`, under the applied
nodal loads (`P`, `teta1..3` columns), initial member strains (thermal
`alfa * temperature` and `initial_strain`) and support settlements.

Nodal mass (`Mass` column) and `density` have no effect on this result; they
only enter [`modal_analysis`](@ref).

Returns a named tuple with:

  - `U`: full displacement vector, length `3*nond`
  - `node_displacement`: `nond`-length vector of `[ux, uy, uz]` per node
  - `member_force`: axial force per member (positive = tension)
  - `member_stress`: axial stress per member, `member_force ./ A`
  - `reactions`: `nond`-length vector of support reactions `[Rx, Ry, Rz]`
    (zero at free nodes; at roller supports, normal to the plane or line)
  - `T1`, `T2`: the parsed node and member tables
"""
function static_analysis(path::AbstractString; density::Float64 = 2770.0)
    T1, T2, T3, T4 = parse_truss_file(path)

    nond = size(T1, 1)
    nomb = size(T2, 1)
    s2 = 0                        # roller constraints are handled by projection, no extra rows
    ndof = 3 * nond

    UN = zeros(Float64, ndof)
    for i in 1:nond
        UN[3*(i-1)+1:3*i] .= T1[i, 11:13]
    end

    _, K, A, c, s, m, L = assemble_stiffness_mass(T1, T2, nomb, nond, s2, density)

    epsilon0 = T2[:, 8] .+ T2[:, 6] .* T2[:, 7]
    P0 = nodal_load_vector(T1, nond, s2, epsilon0, c, s, m, T2, nomb)
    P = P0 - K * UN

    K_reduced, P_reduced, free_dofs, B = apply_boundary_conditions(nond, K, P, T1, T3, T4)
    q = K_reduced \ P_reduced

    U = copy(UN)
    U[free_dofs] .= B * q

    node_displacement = [U[3*(i-1)+1:3*i] for i in 1:nond]

    member_force = zeros(nomb)
    for i in 1:nomb
        n1 = Int(T2[i, 2])
        n2 = Int(T2[i, 3])
        du = U[3*n2-2:3*n2] - U[3*n1-2:3*n1]
        elongation = c[i] * du[1] + s[i] * du[2] + m[i] * du[3]
        EA = T2[i, 5] * A[i]
        member_force[i] = EA * (elongation / L[i] - epsilon0[i])
    end
    member_stress = member_force ./ A

    R = K * U - P0
    reactions = [R[3*(i-1)+1:3*i] for i in 1:nond]

    return (; U, node_displacement, member_force, member_stress, reactions, T1, T2)
end
