const GMSH_LOCK = ReentrantLock()   # Gmsh keeps global state: mesh one plate at a time

"""
    simulate_sample(holes; W, H, mat, ε = 1e-3, cases = LOAD_CASES, mesh_kwargs...)

Mesh one plate and run all load cases. Returns a named tuple with the porosity,
mesh size and, per load case, the plate-averaged stress and strain.
"""
function simulate_sample(holes; W, H, mat::Material, ε = 1e-3, cases = LOAD_CASES, mesh_kwargs...)
    mesh = lock(GMSH_LOCK) do
        mesh_plate(W, H, holes; mesh_kwargs...)
    end
    results = run_all_load_cases(mesh, mat; ε = ε, cases = cases)
    return (porosity = porosity(holes, W, H), n_nodes = size(mesh.nodes, 2),
            n_elements = size(mesh.elems, 2),
            results = [(case = r.case, σ = r.σ, ε = r.ε) for r in results])
end

_fmt(x) = string(round(x; sigdigits = 12))

"""
    generate_dataset(path, n_samples; W = 1.0, H = 1.0, mat = Material(1.0, 0.3),
                     n_holes = 1:5, rmin = 0.01, rmax = 0.05, min_gap = 0.01,
                     edge_margin = 0.1, ε = 1e-3, seed = 1, mesh_kwargs...)

Generate `n_samples` random hole layouts, simulate every load case, and write
one CSV row per sample to `path`. Holes are stored in `max(n_holes)` groups of
columns `x_k, y_k, r_k` (empty when a sample has fewer holes). For each load
case the columns `<case>_eps_xx, _eps_yy, _eps_xy, _sig_xx, _sig_yy, _sig_xy`
hold the plate-averaged strain (tensor shear) and stress.

Samples run in parallel over `Threads.nthreads()` (start Julia with
`--threads=auto`); meshing is serialized because Gmsh is not thread-safe.
"""
function generate_dataset(path::AbstractString, n_samples::Integer;
                          W = 1.0, H = 1.0, mat::Material = Material(1.0, 0.3),
                          n_holes = 1:5, rmin = 0.01, rmax = 0.05, min_gap = 0.01,
                          edge_margin = 0.1, ε = 1e-3, cases = LOAD_CASES, seed = 1,
                          mesh_kwargs...)
    rng = MersenneTwister(seed)
    layouts = [random_holes(rng, rand(rng, n_holes); W = W, H = H, rmin = rmin, rmax = rmax,
                            min_gap = min_gap, edge_margin = edge_margin) for _ in 1:n_samples]
    out = Vector{Any}(undef, n_samples)
    Threads.@threads for s in 1:n_samples
        out[s] = try
            simulate_sample(layouts[s]; W = W, H = H, mat = mat, ε = ε, cases = cases, mesh_kwargs...)
        catch err
            err
        end
    end

    nmax = maximum(n_holes)
    header = ["sample", "n_holes", "porosity", "n_nodes"]
    for k in 1:nmax
        append!(header, ["x_$k", "y_$k", "r_$k"])
    end
    for c in cases, q in ("eps_xx", "eps_yy", "eps_xy", "sig_xx", "sig_yy", "sig_xy")
        push!(header, "$(c)_$q")
    end

    n_failed = 0
    open(path, "w") do io
        println(io, "# PlateWithHoles dataset: W=$W H=$H E=$(mat.E) nu=$(mat.nu) thickness=$(mat.thickness) " *
                    "eps=$ε plane stress, seed=$seed")
        println(io, join(header, ','))
        for s in 1:n_samples
            r = out[s]
            if r isa Exception
                n_failed += 1
                @warn "sample $s failed" exception = r
                continue
            end
            row = [string(s), string(length(layouts[s])), _fmt(r.porosity), string(r.n_nodes)]
            for k in 1:nmax
                if k <= length(layouts[s])
                    h = layouts[s][k]
                    append!(row, _fmt.((h.x, h.y, h.r)))
                else
                    append!(row, ["", "", ""])
                end
            end
            for c in r.results
                append!(row, _fmt.((c.ε.xx, c.ε.yy, c.ε.xy, c.σ.xx, c.σ.yy, c.σ.xy)))
            end
            println(io, join(row, ','))
        end
    end
    return (written = n_samples - n_failed, failed = n_failed, path = path)
end
