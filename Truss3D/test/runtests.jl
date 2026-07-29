using Test
using TrussFEA

const EXAMPLE_FILE = joinpath(@__DIR__, "..", "examples", "72_bar_truss", "data", "72_bar_truss.txt")
const STATIC_EXAMPLE_FILE = joinpath(@__DIR__, "..", "examples", "72_bar_truss_static_load", "data", "72_bar_truss_static_load.txt")

@testset "TrussFEA" begin
    @testset "parse_truss_file" begin
        T1, T2, T3, T4 = TrussFEA.parse_truss_file(EXAMPLE_FILE)
        @test size(T1) == (20, 14)
        @test size(T2) == (72, 8)
        @test size(T3, 2) == 4
        @test size(T4, 2) == 7
    end

    @testset "modal_analysis" begin
        result = TrussFEA.modal_analysis(EXAMPLE_FILE)
        @test length(result.frequencies_hz) > 0
        @test all(isfinite, result.frequencies_hz)
        @test all(f -> f >= 0, result.frequencies_hz)
        @test result.total_mass > 0
    end

    @testset "static_analysis" begin
        result = TrussFEA.static_analysis(STATIC_EXAMPLE_FILE)
        @test length(result.node_displacement) == 20
        @test all(all(isfinite, u) for u in result.node_displacement)

        # Fixed base nodes (17-20) must not move.
        for i in 17:20
            @test result.node_displacement[i] == [0.0, 0.0, 0.0]
        end

        # Loaded top nodes deflect downward under the applied load.
        for i in 1:4
            @test result.node_displacement[i][3] < 0
        end

        # Mass has no effect on a static result.
        r_heavy = TrussFEA.static_analysis(STATIC_EXAMPLE_FILE; density = 1.0e9)
        @test result.U == r_heavy.U
    end
end
