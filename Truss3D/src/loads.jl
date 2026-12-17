"""
    nodal_load_vector(T1, nond, s2, epsilon0, c, s, m, T2, nomb)

Global vector of applied nodal forces plus the equivalent nodal forces of
initial member strains (thermal or mechanical). For a member from node 1 to
node 2 with unit vector `(c, s, m)` and initial strain `ε0`, the equivalent
forces are `-E*A*ε0*(c, s, m)` at node 1 and `+E*A*ε0*(c, s, m)` at node 2.
"""
function nodal_load_vector(T1, nond, s2, epsilon0, c, s, m, T2, nomb)
    ndof = 3 * nond + s2
    P = zeros(ndof)

    for i in 1:nond
        F = T1[i, 7]
        alfa1 = T1[i, 8]
        alfa2 = T1[i, 9]
        alfa3 = T1[i, 10]
        P[3*i-2] = F * cos(pi * alfa1 / 180)
        P[3*i-1] = F * cos(pi * alfa2 / 180)
        P[3*i] = F * cos(pi * alfa3 / 180)
    end

    for i in 1:nomb
        if epsilon0[i] != 0
            e1 = Int(T2[i, 2])
            e2 = Int(T2[i, 3])

            deltaP = T2[i, 5] * T2[i, 4] * epsilon0[i]   # E * A * ε0

            P[3*e1-2] -= c[i] * deltaP
            P[3*e1-1] -= s[i] * deltaP
            P[3*e1] -= m[i] * deltaP

            P[3*e2-2] += c[i] * deltaP
            P[3*e2-1] += s[i] * deltaP
            P[3*e2] += m[i] * deltaP
        end
    end

    return P
end

"""
    evaluate_load_vector(T1, nond, s2, UN, epsilon0, c, s, m, T2, nomb, K)

Build the global load vector: applied nodal forces plus equivalent nodal
forces from initial member strain (thermal or mechanical), minus the
reaction contribution from prescribed support settlements `UN`.
"""
function evaluate_load_vector(T1, nond, s2, UN, epsilon0, c, s, m, T2, nomb, K)
    return nodal_load_vector(T1, nond, s2, epsilon0, c, s, m, T2, nomb) - K * UN
end
