"""
    modal_analysis(path; density = 2770.0)

Run a full modal (free-vibration) analysis of a 3D pin-jointed truss
described by the input file at `path`. Returns a named tuple with:

  - `frequencies_hz`: sorted natural frequencies, in Hz
  - `total_mass`: total structural mass (density * sum(A .* L))
  - `K`, `M`: the reduced (boundary-condition-applied) stiffness and mass
    matrices used for the eigenvalue problem
  - `T1`, `T2`: the parsed node and member tables
"""
function modal_analysis(path::AbstractString; density::Float64 = 2770.0)
    T1, T2, T3, T4 = parse_truss_file(path)

    nond = size(T1, 1)
    nomb = size(T2, 1)
    s2 = count(==(2), T1[:, 5])
    ndof = 3 * nond + s2

    UN = zeros(Float64, ndof)
    for i in 1:nond
        UN[3*(i-1)+1:3*i] .= T1[i, 11:13]
    end

    M0, K, A, c, s, m, L = assemble_stiffness_mass(T1, T2, nomb, nond, s2, density)

    epsilon0 = T2[:, 8] .+ T2[:, 6] .* T2[:, 7]
    P = evaluate_load_vector(T1, nond, s2, UN, epsilon0, c, s, m, T2, nomb, K)

    K_reduced, _ = apply_boundary_conditions(nond, K, P, T1, T3, T4)

    fixed_nodes = findall(==(1), T1[:, 5])
    remove_idx = sort(collect(Iterators.flatten((3*(i-1)+1:3*i for i in fixed_nodes))))
    keep_idx = setdiff(1:ndof, remove_idx)

    M0_reduced = M0[keep_idx, keep_idx]

    lumped_mass = zeros(Float64, ndof)
    for i in 1:nond
        if T1[i, 5] == 0
            lumped_mass[3*(i-1)+1:3*i] .= T1[i, 14]
        end
    end
    M = Diagonal(lumped_mass[keep_idx]) + M0_reduced

    omega2 = eigvals(Matrix(K_reduced), Matrix(M))
    frequencies_hz = sort(sqrt.(max.(real.(omega2), 0.0))) ./ (2π)

    total_mass = sum(L .* A .* density)

    return (; frequencies_hz, total_mass, K = K_reduced, M, T1, T2)
end
