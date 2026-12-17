using Test
using LinearAlgebra
using TrussFEA

const EXAMPLE_FILE = joinpath(@__DIR__, "..", "examples", "72_bar_truss", "data", "72_bar_truss.txt")
const STATIC_EXAMPLE_FILE = joinpath(@__DIR__, "..", "examples", "72_bar_truss_static_load", "data", "72_bar_truss_static_load.txt")

# ---------------------------------------------------------------------------
# Helper: write a small truss in the input-file format.
#   nodes:   (x, y, z, R, R2, P, teta1, teta2, teta3, sx, sy, sz, mass)
#   members: (n1, n2, A, E, alfa, temperature, initial_strain)
#   planes:  (node, a, b, c)               for R = 2, R2 = 1
#   lines:   (node, a, b, c, a2, b2, c2)   for R = 2, R2 = 2
# ---------------------------------------------------------------------------
function write_truss(path, nodes, members; planes = [], lines = [])
    open(path, "w") do io
        println(io, "Coordinates of Nodes")
        println(io, "Node\tx\ty\tz\tR\tR2\tP\tteta1\tteta2\tteta3\tsx\tsy\tsz\tMass")
        for (i, n) in enumerate(nodes)
            println(io, join(string.((i, n...)), '\t'))
        end
        println(io, "Member first node")
        println(io, "Member\tfirst\textreme\tA\tE\talfa\ttemperature\tinitial_strain")
        for (i, m) in enumerate(members)
            println(io, join(string.((i, m...)), '\t'))
        end
        println(io, "If you have roller support")
        println(io, "If your support can move in the plane")
        println(io, "Node\ta\tb\tc")
        for p in planes
            println(io, join(string.(p), '\t'))
        end
        println(io, "If your support can move along a line")
        println(io, "Node\ta\tb\tc\ta2\tb2\tc2")
        for l in lines
            println(io, join(string.(l), '\t'))
        end
    end
    return path
end

# Symmetric tripod: three fixed base nodes on a circle of radius 4 at z = 0,
# apex at (0, 0, 3); every member has length 5. The apex is the FIRST node of
# every member, so loads on a member's first node are exercised.
const H = 3.0
const LBAR = 5.0
const EA = 1.0e-4 * 2.0e11
tripod_base() = [
    (0.0, 4.0, 0.0),
    (-4 * cosd(30), -2.0, 0.0),
    (4 * cosd(30), -2.0, 0.0),
]

function tripod(path; P = 0.0, alfa = 0.0, dT = 0.0)
    base = tripod_base()
    nodes = [
        (b..., 1, 0, 0.0, 0, 0, 0, 0, 0, 0, 0.0) for b in base
    ]
    push!(nodes, (0.0, 0.0, H, 0, 0, abs(P), 90, 90, P < 0 ? 180 : 0, 0, 0, 0, 0.0))
    members = [(4, j, 1.0e-4, 2.0e11, alfa, dT, 0.0) for j in 1:3]
    return write_truss(path, nodes, members)
end

@testset "TrussFEA" begin
    tmp = mktempdir()

    @testset "parse_truss_file" begin
        T1, T2, T3, T4 = TrussFEA.parse_truss_file(EXAMPLE_FILE)
        @test size(T1) == (20, 14)
        @test size(T2) == (72, 8)
        @test size(T3, 2) == 4
        @test size(T4, 2) == 7
    end

    @testset "tripod under a vertical load (analytical)" begin
        P = -1000.0
        r = TrussFEA.static_analysis(tripod(joinpath(tmp, "tripod_load.txt"); P = P))
        uz_exact = P * LBAR^3 / (3 * EA * H^2)
        N_exact = P * LBAR / (3 * H)                 # compression in every bar
        @test r.node_displacement[4] ≈ [0.0, 0.0, uz_exact] atol = 1e-12
        @test r.member_force ≈ fill(N_exact, 3) rtol = 1e-10
        @test r.member_stress ≈ r.member_force ./ 1.0e-4 rtol = 1e-12
        @test sum(r.reactions)[3] ≈ -P rtol = 1e-10  # supports carry the load
        @test norm(sum(r.reactions) .+ [0.0, 0.0, P]) < 1e-8
    end

    @testset "tripod with uniform heating (analytical)" begin
        alfa, dT = 1.2e-5, 100.0
        r = TrussFEA.static_analysis(tripod(joinpath(tmp, "tripod_heat.txt"); alfa = alfa, dT = dT))
        # Statically determinate: free thermal expansion, apex rises, no stress.
        uz_exact = alfa * dT * LBAR^2 / H
        @test r.node_displacement[4] ≈ [0.0, 0.0, uz_exact] atol = 1e-12
        @test maximum(abs, r.member_force) < 1e-6
        @test maximum(norm, r.reactions) < 1e-6
    end

    # Base nodes 1 and 2 fixed, node 3 on a roller, apex 4. Base bars tie node 3
    # to the fixed nodes so the structure is stable.
    function roller_tripod(path; plane = nothing, line = nothing)
        base = tripod_base()
        nodes = [
            (base[1]..., 1, 0, 0.0, 0, 0, 0, 0, 0, 0, 0.0),
            (base[2]..., 1, 0, 0.0, 0, 0, 0, 0, 0, 0, 0.0),
            (base[3]..., 2, plane === nothing ? 2 : 1, 0.0, 0, 0, 0, 0, 0, 0, 50.0),
            (0.0, 0.0, H, 0, 0, 1000.0, 90, 90, 180, 0, 0, 0, 100.0),
        ]
        members = [
            (4, 1, 1.0e-4, 2.0e11, 0, 0, 0),
            (4, 2, 1.0e-4, 2.0e11, 0, 0, 0),
            (4, 3, 1.0e-4, 2.0e11, 0, 0, 0),
            (1, 3, 1.0e-4, 2.0e11, 0, 0, 0),
            (2, 3, 1.0e-4, 2.0e11, 0, 0, 0),
        ]
        planes = plane === nothing ? [] : [(3, plane...)]
        lines = line === nothing ? [] : [(3, line...)]
        return write_truss(path, nodes, members; planes = planes, lines = lines)
    end

    @testset "roller support on a plane" begin
        n = normalize([0.0, 0.0, 1.0])                  # node 3 may slide in the plane z = const
        f = roller_tripod(joinpath(tmp, "roller_plane.txt"); plane = n)
        r = TrussFEA.static_analysis(f)
        u3 = r.node_displacement[3]
        @test abs(dot(n, u3)) < 1e-12                   # constraint satisfied
        @test norm(u3) > 1e-9                           # but the node does move
        @test norm(sum(r.reactions) .+ [0.0, 0.0, -1000.0]) < 1e-6   # global equilibrium
        R3 = r.reactions[3]
        @test norm(R3 - dot(R3, n) * n) < 1e-6          # roller reaction is normal to the plane

        m = TrussFEA.modal_analysis(f)
        @test length(m.frequencies_hz) == 3 + 2         # apex (3) + roller node in-plane (2)
        @test all(isfinite, m.frequencies_hz)
        @test all(>(0), m.frequencies_hz)
    end

    @testset "roller support along a line" begin
        # node 3 may move only along x: intersection of planes y = const and z = const
        f = roller_tripod(joinpath(tmp, "roller_line.txt"); line = (0.0, 1.0, 0.0, 0.0, 0.0, 1.0))
        r = TrussFEA.static_analysis(f)
        u3 = r.node_displacement[3]
        @test abs(u3[2]) < 1e-12 && abs(u3[3]) < 1e-12  # both constraints satisfied
        @test abs(u3[1]) > 1e-9
        @test norm(sum(r.reactions) .+ [0.0, 0.0, -1000.0]) < 1e-6
        @test abs(r.reactions[3][1]) < 1e-6             # no reaction along the line

        m = TrussFEA.modal_analysis(f)
        @test length(m.frequencies_hz) == 3 + 1
        @test all(isfinite, m.frequencies_hz)
    end

    @testset "72-bar truss: modal analysis (regression)" begin
        result = TrussFEA.modal_analysis(EXAMPLE_FILE)
        @test result.frequencies_hz[1:6] ≈ [1.2313, 1.2313, 2.1225, 3.7320, 5.2219, 5.2219] atol = 1e-4
        @test result.total_mass ≈ 60.02 atol = 0.01
        @test all(isfinite, result.frequencies_hz)
    end

    @testset "72-bar truss: static analysis (regression)" begin
        result = TrussFEA.static_analysis(STATIC_EXAMPLE_FILE)
        @test length(result.node_displacement) == 20

        # Fixed base nodes (17-20) must not move.
        for i in 17:20
            @test result.node_displacement[i] == [0.0, 0.0, 0.0]
        end

        # Symmetric load: every top node moves down by the same amount.
        for i in 1:4
            @test result.node_displacement[i][3] ≈ -0.017763 atol = 1e-6
            @test abs.(result.node_displacement[i][1:2]) ≈ [0.000289, 0.000289] atol = 1e-6
        end

        # Reactions balance the four applied loads of 22241.11 N.
        @test sum(result.reactions)[3] ≈ 4 * 22241.11 rtol = 1e-8
        @test maximum(abs, result.member_force) ≈ 20345.2 atol = 0.1

        # Mass has no effect on a static result.
        r_heavy = TrussFEA.static_analysis(STATIC_EXAMPLE_FILE; density = 1.0e9)
        @test result.U == r_heavy.U
    end
end
