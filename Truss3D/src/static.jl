"""
    static_analysis(path; density = 2770.0)

Solve the linear-static equilibrium problem `K * U = P` for a 3D
pin-jointed truss described by the input file at `path`, returning the
displacement at every node under the applied loads (`P`, `teta1..3`
columns in the node table).

Nodal mass (`Mass` column) has no effect on this result — it only enters
[`modal_analysis`](@ref) — but is still read from the same input file.

Returns a named tuple with:

  - `U`: full displacement vector, length `3*nond + s2`
  - `node_displacement`: `nond`-length vector of `[ux, uy, uz]` per node
  - `T1`, `T2`: the parsed node and member tables
"""
function static_analysis(path::AbstractString; density::Float64 = 2770.0)
    T1, T2, T3, T4 = parse_truss_file(path)

    nond = size(T1, 1)
    nomb = size(T2, 1)
    s2 = count(==(2), T1[:, 5])
    ndof = 3 * nond + s2

    UN = zeros(Float64, ndof)
    for i in 1:nond
        UN[3*(i-1)+1:3*i] .= T1[i, 11:13]
    end

    _, K, _, c, s, m, _ = assemble_stiffness_mass(T1, T2, nomb, nond, s2, density)

    epsilon0 = T2[:, 8] .+ T2[:, 6] .* T2[:, 7]
    P = evaluate_load_vector(T1, nond, s2, UN, epsilon0, c, s, m, T2, nomb, K)

    K_reduced, P_reduced = apply_boundary_conditions(nond, K, P, T1, T3, T4)
    u_reduced = K_reduced \ P_reduced

    fixed_nodes = findall(==(1), T1[:, 5])
    remove_idx = sort(collect(Iterators.flatten((3*(i-1)+1:3*i for i in fixed_nodes))))
    keep_idx = setdiff(1:ndof, remove_idx)

    U = copy(UN)
    U[keep_idx] .= u_reduced

    node_displacement = [U[3*(i-1)+1:3*i] for i in 1:nond]

    return (; U, node_displacement, T1, T2)
end
