# Kirsch check: one hole of radius a at the centre of a W × W plate (W/a = 40),
# uniaxial tension along x. Compares the stress concentration and the stress
# field near the hole with the Kirsch solution, for several mesh densities.
using PlateWithHoles, LinearAlgebra, Printf

mat = Material(1.0, 0.3)
W, a = 1.0, 0.025
hole = [Hole(0.0, 0.0, a)]
# finite-width correction (Heywood): gross-section Kt for d/W = 2a/W
dW = 2a / W
Kt_heywood = (2 + (1 - dW)^3) / (1 - dW)

@printf("%7s %8s %9s %10s %10s %12s\n", "n_circ", "nodes", "Kt(0,a)", "σyy(a,0)", "Kirsch Kt", "field err")
for n_circ in (16, 32, 64, 128)
    m = mesh_plate(W, W, hole; h_far = W / 20, n_circ = n_circ)
    r = run_load_case(m, mat, :uniaxial_x)
    σ∞ = r.σ.xx                                   # plate-averaged (= nominal) stress
    S = nodal_stress(m, mat, r.u)
    x, y = m.nodes[1, :], m.nodes[2, :]
    top = argmin((x .- 0).^2 .+ (y .- a).^2)       # node at (0, a): hoop stress 3σ∞
    side = argmin((x .- a).^2 .+ (y .- 0).^2)      # node at (a, 0): hoop stress -σ∞
    # field error: nodes with a ≤ r ≤ 4a, max |σ_FE - σ_Kirsch| / σ∞
    rr = hypot.(x, y)
    near = findall((rr .>= a * (1 - 1e-9)) .& (rr .<= 4a))
    err = maximum(maximum(abs.(S[:, i] .- collect(kirsch_stress(σ∞, a, x[i], y[i])))) for i in near) / σ∞
    @printf("%7d %8d %9.4f %10.4f %10.4f %12.2e\n", n_circ, size(m.nodes, 2),
            S[1, top] / σ∞, S[2, side] / σ∞, 3.0, err)
end
@printf("Heywood finite-width Kt for d/W = %.2f: %.4f (Kirsch, infinite plate: 3)\n", dW, Kt_heywood)
