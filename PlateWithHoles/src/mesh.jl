"""
    PlateMesh

Second-order triangular mesh of the plate.

  - `nodes`: 2 × nnode coordinates
  - `elems`: 6 × nelem connectivity (Gmsh order: 3 vertices, then the midside
    nodes of edges 1-2, 2-3, 3-1)
  - `outer_edges`: 3 × nedge connectivity of the 3-node line elements on the
    outer rectangle (end, end, middle), used for boundary averages
  - `left`, `right`, `bottom`, `top`: node indices on each outer edge
  - `W`, `H`: plate width and height
"""
struct PlateMesh
    nodes::Matrix{Float64}
    elems::Matrix{Int}
    outer_edges::Matrix{Int}
    left::Vector{Int}
    right::Vector{Int}
    bottom::Vector{Int}
    top::Vector{Int}
    W::Float64
    H::Float64
end

"""
    mesh_plate(W, H, holes; h_far = W/40, h_hole = nothing, n_circ = 64,
               growth = 0.15, verbose = false) -> PlateMesh

Mesh the plate `[-W/2, W/2] × [-H/2, H/2]` minus the circular `holes` with
6-node triangles using Gmsh.

The element size is `h_far` away from the holes and `h_hole` on each hole
boundary (default: `2π r_min / n_circ`, i.e. `n_circ` elements around the
smallest hole); between them it grows linearly with distance at rate `growth`.
"""
function mesh_plate(W, H, holes; h_far = W / 40, h_hole = nothing, n_circ = 64,
                    growth = 0.15, verbose = false)
    W, H = Float64(W), Float64(H)
    hh = isempty(holes) ? h_far : something(h_hole, 2π * minimum(h.r for h in holes) / n_circ)

    gmsh.initialize()
    try
        gmsh.option.setNumber("General.Terminal", verbose ? 1 : 0)
        gmsh.option.setNumber("General.Verbosity", verbose ? 5 : 0)
        gmsh.model.add("plate")
        occ = gmsh.model.occ
        rect = occ.addRectangle(-W / 2, -H / 2, 0.0, W, H)
        if !isempty(holes)
            disks = [(2, occ.addDisk(h.x, h.y, 0.0, h.r, h.r)) for h in holes]
            occ.cut([(2, rect)], disks)
        end
        occ.synchronize()

        surfaces = gmsh.model.getEntities(2)
        curves = [abs(c[2]) for c in gmsh.model.getBoundary(surfaces, false, false, false)]
        tol = 1e-5 * max(W, H)            # Gmsh pads bounding boxes by ~1e-7
        is_outer(c) = begin
            xmin, ymin, _, xmax, ymax, _ = gmsh.model.getBoundingBox(1, c)
            (abs(xmin - xmax) < tol && (abs(xmin + W / 2) < tol || abs(xmin - W / 2) < tol)) ||
                (abs(ymin - ymax) < tol && (abs(ymin + H / 2) < tol || abs(ymin - H / 2) < tol))
        end
        outer_curves = filter(is_outer, curves)
        hole_curves = filter(!is_outer, curves)

        gmsh.option.setNumber("Mesh.MeshSizeFromPoints", 0)
        gmsh.option.setNumber("Mesh.MeshSizeFromCurvature", 0)
        gmsh.option.setNumber("Mesh.MeshSizeExtendFromBoundary", 0)
        gmsh.option.setNumber("Mesh.Algorithm", 6)              # Frontal-Delaunay
        gmsh.option.setNumber("Mesh.MeshSizeMax", h_far)
        if !isempty(hole_curves)
            fd = gmsh.model.mesh.field.add("Distance")
            gmsh.model.mesh.field.setNumbers(fd, "CurvesList", hole_curves)
            gmsh.model.mesh.field.setNumber(fd, "Sampling", 200)
            ft = gmsh.model.mesh.field.add("Threshold")
            gmsh.model.mesh.field.setNumber(ft, "InField", fd)
            gmsh.model.mesh.field.setNumber(ft, "SizeMin", hh)
            gmsh.model.mesh.field.setNumber(ft, "SizeMax", h_far)
            gmsh.model.mesh.field.setNumber(ft, "DistMin", 0.0)
            gmsh.model.mesh.field.setNumber(ft, "DistMax", max((h_far - hh) / growth, 1e-12))
            gmsh.model.mesh.field.setAsBackgroundMesh(ft)
        else
            gmsh.option.setNumber("Mesh.MeshSizeMin", h_far)
        end

        gmsh.model.mesh.generate(2)
        gmsh.model.mesh.setOrder(2)

        tags, coords, _ = gmsh.model.mesh.getNodes()
        idx = Dict{Int,Int}(Int(t) => i for (i, t) in enumerate(tags))
        nodes = reshape(coords, 3, :)[1:2, :]

        etypes, _, enodes = gmsh.model.mesh.getElements(2)
        k = findfirst(==(9), etypes)                     # 9 = 6-node triangle
        k === nothing && error("Gmsh did not return 6-node triangles")
        elems = [idx[Int(t)] for t in reshape(enodes[k], 6, :)]

        edge_conn = Vector{Vector{Int}}()
        for c in outer_curves
            lt, _, ln = gmsh.model.mesh.getElements(1, c)
            j = findfirst(==(8), lt)                     # 8 = 3-node line
            for e in eachcol(reshape(ln[j], 3, :))
                push!(edge_conn, [idx[Int(t)] for t in e])
            end
        end
        outer_edges = reduce(hcat, edge_conn)

        btol = 1e-9 * max(W, H)
        x, y = nodes[1, :], nodes[2, :]
        left = findall(abs.(x .+ W / 2) .< btol)
        right = findall(abs.(x .- W / 2) .< btol)
        bottom = findall(abs.(y .+ H / 2) .< btol)
        top = findall(abs.(y .- H / 2) .< btol)

        return PlateMesh(nodes, elems, outer_edges, left, right, bottom, top, W, H)
    finally
        gmsh.finalize()
    end
end
