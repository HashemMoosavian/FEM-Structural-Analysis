# 6-node (quadratic) triangle, plane stress.

"""
    plane_stress_D(mat) -> 3×3 matrix

Plane-stress elasticity matrix for Voigt order (σxx, σyy, σxy) and engineering
shear strain (εxx, εyy, γxy).
"""
function plane_stress_D(mat::Material)
    E, ν = mat.E, mat.nu
    return E / (1 - ν^2) * [1 ν 0; ν 1 0; 0 0 (1 - ν) / 2]
end

# 6-point Gauss rule on the reference triangle (degree 4), weights sum to 1/2.
const TRI_GAUSS = let
    a, b = 0.445948490915965, 0.091576213509771
    wa, wb = 0.223381589678011 / 2, 0.109951743655322 / 2
    pts = [(a, a), (1 - 2a, a), (a, 1 - 2a), (b, b), (1 - 2b, b), (b, 1 - 2b)]
    wts = [wa, wa, wa, wb, wb, wb]
    (pts, wts)
end

# Natural coordinates of the 6 nodes (Gmsh order).
const T6_NODES = [(0.0, 0.0), (1.0, 0.0), (0.0, 1.0), (0.5, 0.0), (0.5, 0.5), (0.0, 0.5)]

"""Shape-function derivatives w.r.t. (ξ, η) at a point: 2×6 matrix."""
function t6_dN(ξ, η)
    L1 = 1 - ξ - η
    # dN/dξ and dN/dη, with dL1/dξ = dL1/dη = -1
    dξ = [-(4L1 - 1), 4ξ - 1, 0.0, 4(L1 - ξ), 4η, -4η]
    dη = [-(4L1 - 1), 0.0, 4η - 1, -4ξ, 4ξ, 4(L1 - η)]
    return permutedims(hcat(dξ, dη))
end

"""B matrix (3×12) and Jacobian determinant at (ξ, η) for element coordinates `xe` (2×6)."""
function t6_B(xe, ξ, η)
    dN = t6_dN(ξ, η)
    J = dN * permutedims(xe)                 # 2×2: [dx/dξ dy/dξ; dx/dη dy/dη]
    detJ = det(J)
    dNx = J \ dN                             # derivatives w.r.t. (x, y)
    B = zeros(3, 12)
    for a in 1:6
        B[1, 2a-1] = dNx[1, a]
        B[2, 2a] = dNx[2, a]
        B[3, 2a-1] = dNx[2, a]
        B[3, 2a] = dNx[1, a]
    end
    return B, detJ
end

"""Element stiffness matrix (12×12)."""
function t6_stiffness(xe, D, t)
    Ke = zeros(12, 12)
    pts, wts = TRI_GAUSS
    for (p, w) in zip(pts, wts)
        B, detJ = t6_B(xe, p[1], p[2])
        detJ > 0 || error("inverted or degenerate element (detJ = $detJ)")
        Ke .+= (B' * D * B) .* (w * detJ * t)
    end
    return Ke
end
