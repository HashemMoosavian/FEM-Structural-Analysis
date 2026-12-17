using Test
using Random
using PlateWithHoles

const MAT = Material(1.0, 0.3)

effective(rs) = (E = rs[1].σ.xx / rs[1].ε.xx, nu = -rs[1].ε.yy / rs[1].ε.xx,
                 biaxial = rs[3].σ.xx / rs[3].ε.xx, G = rs[4].σ.xy / (2rs[4].ε.xy))

@testset "PlateWithHoles" begin
    @testset "geometry" begin
        @test porosity([Hole(0, 0, 0.1)], 1.0, 1.0) ≈ π * 0.01
        @test valid_layout([Hole(0, 0, 0.1), Hole(0.3, 0, 0.1)], 1.0, 1.0; min_gap = 0.05)
        @test !valid_layout([Hole(0, 0, 0.1), Hole(0.15, 0, 0.1)], 1.0, 1.0)     # overlap
        @test !valid_layout([Hole(0.45, 0, 0.1)], 1.0, 1.0)                       # outside
        holes = random_holes(MersenneTwister(1), 8; W = 1.0, H = 1.0, rmin = 0.02, rmax = 0.06,
                             min_gap = 0.02, edge_margin = 0.05)
        @test length(holes) == 8
        @test valid_layout(holes, 1.0, 1.0; min_gap = 0.02, edge_margin = 0.05)
    end

    @testset "plate without holes reproduces the exact solution" begin
        m = mesh_plate(1.0, 1.0, Hole[]; h_far = 0.1)
        th = plane_stress_moduli(MAT)
        ε = 1e-3
        rs = run_all_load_cases(m, MAT; ε = ε)
        @test rs[1].σ.xx ≈ th.E * ε atol = 1e-14
        @test rs[1].ε.yy ≈ -th.nu * ε atol = 1e-14
        @test rs[2].σ.yy ≈ th.E * ε atol = 1e-14
        @test rs[3].σ.xx ≈ th.biaxial * ε atol = 1e-14
        @test rs[3].σ.yy ≈ th.biaxial * ε atol = 1e-14
        @test rs[4].σ.xy ≈ th.G * ε atol = 1e-14          # γ = ε
        @test rs[4].ε.xy ≈ ε / 2 atol = 1e-15
    end

    @testset "Kirsch stress concentration" begin
        a = 0.025                                         # W / a = 40
        m = mesh_plate(1.0, 1.0, [Hole(0, 0, a)]; h_far = 0.05, n_circ = 64)
        r = run_load_case(m, MAT, :uniaxial_x)
        S = nodal_stress(m, MAT, r.u)
        x, y = m.nodes[1, :], m.nodes[2, :]
        top = argmin(x .^ 2 .+ (y .- a) .^ 2)
        side = argmin((x .- a) .^ 2 .+ y .^ 2)
        @test S[1, top] / r.σ.xx ≈ 3.0 rtol = 0.01        # σxx at (0, a) = 3σ∞
        @test S[2, side] / r.σ.xx ≈ -1.0 rtol = 0.02      # σyy at (a, 0) = -σ∞
    end

    @testset "dilute limit of the effective moduli" begin
        th = plane_stress_moduli(MAT)
        holes = [Hole(0, 0, 0.02)]
        f = porosity(holes, 1.0, 1.0)
        m = mesh_plate(1.0, 1.0, holes; h_far = 0.05, n_circ = 48)
        e = effective(run_all_load_cases(m, MAT))
        d = dilute_effective_moduli(MAT, f)
        # compare the O(f) change from the solid plate
        @test th.E - e.E ≈ th.E - d.E rtol = 0.01
        @test th.G - e.G ≈ th.G - d.G rtol = 0.01
        @test th.biaxial - e.biaxial ≈ th.biaxial - d.biaxial rtol = 0.01
        @test e.nu - th.nu ≈ d.nu - th.nu rtol = 0.02
    end

    @testset "square-symmetric layout: x and y responses agree" begin
        holes = [Hole(s * 0.2, t * 0.2, 0.05) for s in (-1, 1) for t in (-1, 1)]
        s = simulate_sample(holes; W = 1.0, H = 1.0, mat = MAT, n_circ = 32, h_far = 0.05)
        @test s.results[1].σ.xx ≈ s.results[2].σ.yy rtol = 1e-6
        @test s.results[3].σ.xx ≈ s.results[3].σ.yy rtol = 1e-6
    end

    @testset "dataset generation" begin
        path = joinpath(mktempdir(), "data.csv")
        r = generate_dataset(path, 3; n_holes = 1:2, n_circ = 24, h_far = 0.1, seed = 2)
        @test r.written == 3 && r.failed == 0
        lines = readlines(path)
        @test startswith(lines[1], "# PlateWithHoles dataset")
        header = split(lines[2], ',')
        @test length(lines) == 2 + 3
        @test all(length(split(l, ',')) == length(header) for l in lines[3:end])
        @test "simple_shear_sig_xy" in header && "x_2" in header
    end
end
