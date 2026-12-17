# Dilute-limit check: one hole at the centre of a 1 × 1 plate. For small
# porosity f the effective moduli must approach the non-interacting theory
# (plane stress): E/(1+3f), (ν+f)/(1+3f), 1/G_eff = 1/G + 8f/E, E/(1-ν+2f).
# Compared on the *change* from the solid value, which is O(f).
using PlateWithHoles, Printf

mat = Material(1.0, 0.3)
th0 = plane_stress_moduli(mat)
eff(rs) = (E = rs[1].σ.xx / rs[1].ε.xx, nu = -rs[1].ε.yy / rs[1].ε.xx,
           G = rs[4].σ.xy / (2rs[4].ε.xy), biaxial = rs[3].σ.xx / rs[3].ε.xx)

println("Mesh convergence of the effective moduli (a = 0.05, f = 0.00785):")
@printf("%7s %8s %12s %12s %12s %12s\n", "n_circ", "nodes", "E_eff", "nu_eff", "G_eff", "biaxial")
for n_circ in (16, 32, 64, 128)
    m = mesh_plate(1.0, 1.0, [Hole(0, 0, 0.05)]; h_far = 0.05, n_circ = n_circ)
    e = eff(run_all_load_cases(m, mat))
    @printf("%7d %8d %12.8f %12.8f %12.8f %12.8f\n", n_circ, size(m.nodes, 2), e.E, e.nu, e.G, e.biaxial)
end

println("\nChange from the solid plate, FEM vs dilute theory (n_circ = 64):")
@printf("%6s %9s | %9s %9s | %9s %9s | %9s %9s | %9s %9s\n", "a", "f",
        "ΔE FEM", "theory", "Δν FEM", "theory", "ΔG FEM", "theory", "Δbi FEM", "theory")
for a in (0.01, 0.02, 0.04, 0.08)
    m = mesh_plate(1.0, 1.0, [Hole(0, 0, a)]; h_far = 0.05, n_circ = 64)
    e = eff(run_all_load_cases(m, mat))
    f = porosity([Hole(0, 0, a)], 1.0, 1.0)
    d = dilute_effective_moduli(mat, f)
    @printf("%6.2f %9.5f | %9.6f %9.6f | %9.6f %9.6f | %9.6f %9.6f | %9.6f %9.6f\n", a, f,
            th0.E - e.E, th0.E - d.E, e.nu - th0.nu, d.nu - th0.nu,
            th0.G - e.G, th0.G - d.G, th0.biaxial - e.biaxial, th0.biaxial - d.biaxial)
end
