# Generate a dataset of random hole layouts and their plate-averaged responses.
#
#   julia --project=. --threads=auto scripts/generate_dataset.jl [n_samples] [output.csv] [seed]
#
# Edit the settings below for the plate, material, hole statistics and mesh density.
using PlateWithHoles

n_samples = length(ARGS) >= 1 ? parse(Int, ARGS[1]) : 100
outfile = length(ARGS) >= 2 ? ARGS[2] : joinpath(@__DIR__, "..", "data", "dataset.csv")
seed = length(ARGS) >= 3 ? parse(Int, ARGS[3]) : 1
mkpath(dirname(outfile))

settings = (
    W = 1.0, H = 1.0,                 # plate size
    mat = Material(1.0, 0.3),         # E (results scale with E), Poisson's ratio
    n_holes = 1:5,                    # number of holes per sample (uniform)
    rmin = 0.01, rmax = 0.05,         # hole radii (uniform)
    min_gap = 0.01,                   # minimum ligament between holes
    edge_margin = 0.1,                # minimum distance from holes to the plate edges
    ε = 1e-3,                         # applied strain (linear: responses scale with ε)
    n_circ = 48, h_far = 0.05,        # mesh: elements around the smallest hole, far-field size
)

t = @elapsed r = generate_dataset(outfile, n_samples; seed = seed, settings...)
println("wrote $(r.written) samples ($(r.failed) failed) to $(r.path) in $(round(t, digits = 1)) s " *
        "using $(Threads.nthreads()) threads")
