# Reference solutions from the theory of elasticity (plane stress).

"""
    plane_stress_moduli(mat)

Moduli of the solid plate: Young's modulus `E`, Poisson's ratio `nu`, shear
modulus `G = E / (2(1 + ν))`, and the equibiaxial modulus `E / (1 - ν)`
(σ / ε under equal strain in x and y).
"""
plane_stress_moduli(mat::Material) =
    (E = mat.E, nu = mat.nu, G = mat.E / (2(1 + mat.nu)), biaxial = mat.E / (1 - mat.nu))

"""
    kirsch_stress(σ∞, a, x, y) -> (σxx, σyy, σxy)

Kirsch solution: stresses around a circular hole of radius `a` centred at the
origin in an infinite plate under uniaxial tension `σ∞` along x.
"""
function kirsch_stress(σ∞, a, x, y)
    r = hypot(x, y)
    θ = atan(y, x)
    ρ2 = (a / r)^2
    ρ4 = ρ2^2
    c2, s2 = cos(2θ), sin(2θ)
    σrr = σ∞ / 2 * (1 - ρ2) + σ∞ / 2 * (1 - 4ρ2 + 3ρ4) * c2
    σθθ = σ∞ / 2 * (1 + ρ2) - σ∞ / 2 * (1 + 3ρ4) * c2
    σrθ = -σ∞ / 2 * (1 + 2ρ2 - 3ρ4) * s2
    c, s = cos(θ), sin(θ)
    σxx = σrr * c^2 + σθθ * s^2 - 2σrθ * s * c
    σyy = σrr * s^2 + σθθ * c^2 + 2σrθ * s * c
    σxy = (σrr - σθθ) * s * c + σrθ * (c^2 - s^2)
    return (σxx, σyy, σxy)
end

"""
    dilute_effective_moduli(mat, f)

Effective moduli of a plate with a dilute (non-interacting) distribution of
circular holes at porosity `f`, plane stress, exact to first order in `f`:

  E_eff = E / (1 + 3f),   ν_eff = (ν + f) / (1 + 3f),
  1/G_eff = 1/G + 8f/E,   biaxial modulus = E / (1 - ν + 2f).
"""
function dilute_effective_moduli(mat::Material, f)
    E, ν = mat.E, mat.nu
    G = E / (2(1 + ν))
    return (E = E / (1 + 3f), nu = (ν + f) / (1 + 3f),
            G = 1 / (1 / G + 8f / E), biaxial = E / (1 - ν + 2f))
end
