"""
    evaluate_load_vector(T1, nond, s2, UN, epsilon0, c, s, m, T2, nomb, K)

Build the global load vector: applied nodal forces plus equivalent nodal
forces from initial member strain (thermal or mechanical), minus the
reaction contribution from prescribed support settlements `UN`.
"""
function evaluate_load_vector(T1, nond, s2, UN, epsilon0, c, s, m, T2, nomb, K)
    ndof = 3 * nond + s2
    P = zeros(ndof)

    for i in 1:nond
        F = T1[i, 7]
        alfa1 = T1[i, 8]
        alfa2 = T1[i, 9]
        alfa3 = T1[i, 10]
        P[3i-2] = F * cos(pi * alfa1 / 180)
        P[3i-1] = F * cos(pi * alfa2 / 180)
        P[3i] = F * cos(pi * alfa3 / 180)
    end

    for i in 1:nomb
        if T2[i, 7] != 0 || T2[i, 8] != 0
            e1 = Int(T2[i, 2])
            e2 = Int(T2[i, 3])

            deltaP = T2[i, 5] * T2[i, 4] * epsilon0[i]

            P[3e1-2] += -c[i] * deltaP
            P[3e1-1] += -s[i] * deltaP
            P[3e1] += m[i] * deltaP

            P[3e2-2] += c[i] * deltaP
            P[3e2-1] += s[i] * deltaP
            P[3e2] += m[i] * deltaP
        end
    end

    return P - K * UN
end
