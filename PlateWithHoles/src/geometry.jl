"""
    Hole(x, y, r)

Circular hole with centre `(x, y)` and radius `r`. The plate is the rectangle
`[-W/2, W/2] × [-H/2, H/2]`, centred at the origin.
"""
struct Hole
    x::Float64
    y::Float64
    r::Float64
end

"""
    Material(E, nu; thickness = 1.0)

Isotropic linear-elastic material in plane stress.
"""
struct Material
    E::Float64
    nu::Float64
    thickness::Float64
end
Material(E, nu; thickness = 1.0) = Material(Float64(E), Float64(nu), Float64(thickness))

"""
    porosity(holes, W, H)

Area fraction of the holes, `f = Σ π r² / (W H)`.
"""
porosity(holes, W, H) = sum((π * h.r^2 for h in holes); init = 0.0) / (W * H)

"""
    valid_layout(holes, W, H; min_gap = 0.0, edge_margin = 0.0) -> Bool

`true` if every hole lies inside the plate at least `edge_margin` away from the
outer edges, and every pair of holes is separated by a ligament of at least
`min_gap` (distance between centres ≥ r1 + r2 + min_gap).
"""
function valid_layout(holes, W, H; min_gap = 0.0, edge_margin = 0.0)
    for h in holes
        (abs(h.x) + h.r + edge_margin <= W / 2 && abs(h.y) + h.r + edge_margin <= H / 2) || return false
    end
    for i in eachindex(holes), j in i+1:lastindex(holes)
        a, b = holes[i], holes[j]
        hypot(a.x - b.x, a.y - b.y) >= a.r + b.r + min_gap || return false
    end
    return true
end

"""
    random_holes(rng, n; W, H, rmin, rmax, min_gap, edge_margin, max_tries = 10_000)

Place `n` non-overlapping holes with radii uniform in `[rmin, rmax]` and centres
uniform in the admissible region (random sequential addition). Throws an error
if a hole cannot be placed in `max_tries` attempts.
"""
function random_holes(rng::AbstractRNG, n::Integer; W, H, rmin, rmax,
                      min_gap = 0.0, edge_margin = 0.0, max_tries = 10_000)
    holes = Hole[]
    for _ in 1:n
        placed = false
        for _ in 1:max_tries
            r = rmin + (rmax - rmin) * rand(rng)
            xmax = W / 2 - r - edge_margin
            ymax = H / 2 - r - edge_margin
            (xmax > 0 && ymax > 0) || continue
            cand = Hole((2rand(rng) - 1) * xmax, (2rand(rng) - 1) * ymax, r)
            if valid_layout(vcat(holes, cand), W, H; min_gap = min_gap, edge_margin = edge_margin)
                push!(holes, cand)
                placed = true
                break
            end
        end
        placed || error("could not place hole $(length(holes) + 1) of $n after $max_tries tries")
    end
    return holes
end
