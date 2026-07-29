"""
Parsing of the plain-text truss input format.

The input file is organized into five tab-separated sections, each
introduced by a free-text title line:

  1. "Coordinates of Nodes"                         -> node table   (14 columns)
  2. "Member first node"                             -> member table (8 columns)
  3. "If you have roller support"                    -> unused (no data rows)
  4. "If your support can move in the plane"         -> plane constraints (4 columns)
  5. "If your support can move along a line"         -> line constraints  (7 columns)

Column layouts:

  T1 (nodes, 14 cols):
    Node, x, y, z, R, R2, P, teta1, teta2, teta3,
    settlement_x, settlement_y, settlement_z, Mass

  T2 (members, 8 cols):
    Member, first_node, extreme_node, A, E, alfa, temperature, initial_strain

  T3 (plane constraints, 4 cols):   Node, a, b, c
  T4 (line constraints, 7 cols):    Node, a, b, c, a', b', c'
"""

const SECTION_TITLES = [
    "Coordinates of Nodes",
    "Member first node",
    "If you have roller support",
    "If your support can move in the plane",
    "If your support can move along a line",
]

const NUMERIC_TOKEN = r"^[-+]?[0-9]+(\.[0-9]*)?([eE][-+]?[0-9]+)?$"

_normalize(line::AbstractString) = join(split(replace(line, '\t' => ' ')), " ")

function _find_section_starts(lines::Vector{String})
    starts = Dict{String,Int}()
    for (i, line) in enumerate(lines)
        norm = _normalize(line)
        for title in SECTION_TITLES
            if !haskey(starts, title) && startswith(norm, title)
                starts[title] = i
            end
        end
    end
    for title in SECTION_TITLES
        haskey(starts, title) || error("Could not find section '$title' in input file")
    end
    return starts
end

function _numeric_rows(lines::Vector{String}, rng::UnitRange{Int})
    rows = Vector{Vector{Float64}}()
    for i in rng
        (i < 1 || i > length(lines)) && continue
        toks = split(replace(lines[i], '\t' => ' '))
        isempty(toks) && continue
        if all(tok -> occursin(NUMERIC_TOKEN, tok), toks)
            push!(rows, parse.(Float64, toks))
        end
    end
    return rows
end

function _to_matrix(rows::Vector{Vector{Float64}}, ncols::Int)
    isempty(rows) && return Matrix{Float64}(undef, 0, ncols)
    mat = Matrix{Float64}(undef, length(rows), ncols)
    for (r, row) in enumerate(rows)
        mat[r, :] = row[1:ncols]
    end
    return mat
end

"""
    parse_truss_file(path) -> (T1, T2, T3, T4)

Parse a tab-separated truss input file into node, member, and constraint
tables. See the module docstring above for column layouts.
"""
function parse_truss_file(path::AbstractString)
    lines = readlines(path)
    starts = _find_section_starts(lines)

    ordered_titles = sort(SECTION_TITLES, by = t -> starts[t])
    bounds = Dict{String,UnitRange{Int}}()
    for (k, title) in enumerate(ordered_titles)
        first_row = starts[title] + 1
        last_row = k < length(ordered_titles) ? starts[ordered_titles[k+1]] - 1 : length(lines)
        bounds[title] = first_row:last_row
    end

    T1 = _to_matrix(_numeric_rows(lines, bounds["Coordinates of Nodes"]), 14)
    T2 = _to_matrix(_numeric_rows(lines, bounds["Member first node"]), 8)
    T3 = _to_matrix(_numeric_rows(lines, bounds["If your support can move in the plane"]), 4)
    T4 = _to_matrix(_numeric_rows(lines, bounds["If your support can move along a line"]), 7)

    return T1, T2, T3, T4
end
