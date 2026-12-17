"""
    modal_analysis(path; density = 2770.0)

Run a full modal (free-vibration) analysis of a 3D pin-jointed truss
described by the input file at `path`. The mass matrix is the consistent
member mass (`density * A * L`) plus the lumped nodal masses (`Mass` column).
Fixed supports are removed and roller supports are applied by projection
(see [`reduction_basis`](@ref)).

`density` (default 2770.0, aluminium in kg/m³) is the material density of the
members; it is not read from the input file.

Returns a named tuple with:

  - `frequencies_hz`: sorted natural frequencies, in Hz
  - `total_mass`: total structural mass (density * sum(A .* L)), without nodal masses
  - `K`, `M`: the reduced (boundary-condition-applied) stiffness and mass
    matrices used for the eigenvalue problem
  - `T1`, `T2`: the parsed node and member tables
"""
function modal_analysis(path::AbstractString; density::Float64 = 2770.0)
    T1, T2, T3, T4 = parse_truss_file(path)

    nond = size(T1, 1)
    nomb = size(T2, 1)
    s2 = 0                        # roller constraints are handled by projection, no extra rows
    ndof = 3 * nond

    M0, K, A, c, s, m, L = assemble_stiffness_mass(T1, T2, nomb, nond, s2, density)

    lumped_mass = zeros(Float64, ndof)
    for i in 1:nond
        lumped_mass[3*(i-1)+1:3*i] .= T1[i, 14]
    end
    M_full = Matrix(M0) + Diagonal(lumped_mass)

    P = zeros(ndof)                # loads play no role in the eigenvalue problem
    K_reduced, _, free_dofs, B = apply_boundary_conditions(nond, K, P, T1, T3, T4)
    M_reduced = Symmetric(B' * M_full[free_dofs, free_dofs] * B)

    omega2 = eigvals(K_reduced, M_reduced)
    frequencies_hz = sort(sqrt.(max.(real.(omega2), 0.0))) ./ (2π)

    total_mass = sum(L .* A .* density)

    return (; frequencies_hz, total_mass, K = K_reduced, M = M_reduced, T1, T2)
end
