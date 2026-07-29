# TrussFEA.jl

A small finite-element package for static and modal analysis of 3D
pin-jointed (truss) structures, written in Julia.

Given a plain-text description of a truss's nodes, members, supports, and
loads, it assembles the global stiffness and consistent mass matrices,
applies boundary conditions (fixed supports and multipoint constraints for
roller supports on a plane or a line), and solves the generalized
eigenvalue problem for natural frequencies.

## Project layout

```
.
├── Project.toml          # package manifest
├── src/
│   ├── TrussFEA.jl        # module entry point
│   ├── io.jl               # input file parsing
│   ├── stiffness.jl        # global stiffness / mass matrix assembly
│   ├── loads.jl             # load vector assembly
│   ├── boundary.jl          # boundary conditions / constraints
│   ├── analysis.jl          # modal_analysis driver
│   └── static.jl            # static_analysis driver
├── examples/               # runnable examples, one folder each
│   ├── 72_bar_truss/
│   │   ├── data/72_bar_truss.txt
│   │   └── run_example.jl
│   └── 72_bar_truss_static_load/
│       ├── data/72_bar_truss_static_load.txt
│       └── run_example.jl
└── test/
    └── runtests.jl
```

## Requirements

- Julia 1.6+
- `LinearAlgebra` and `SparseArrays` (both part of the Julia standard
  library, no extra install needed)

## Running an example

From the repository root:

```bash
julia examples/72_bar_truss/run_example.jl
```

This parses `examples/72_bar_truss/data/72_bar_truss.txt`, runs a modal
analysis, and prints the natural frequencies and total structural mass.

```bash
julia examples/72_bar_truss_static_load/run_example.jl
```

This parses `examples/72_bar_truss_static_load/data/72_bar_truss_static_load.txt`
(same geometry as above, but with a downward point load specified via the
`P`/`teta1..3` columns at each of the four free top nodes) and prints the
static displacement at every node. The `Mass` column is still present in
the file but has no effect on a static result — it only matters for
`modal_analysis`.

## Running the tests

```bash
julia --project=. -e 'using Pkg; Pkg.test()'
```

## Usage in your own script

```julia
using Pkg
Pkg.activate(".")
using TrussFEA

result = TrussFEA.modal_analysis("path/to/your_truss.txt")
result.frequencies_hz   # sorted natural frequencies, Hz
result.total_mass       # total structural mass

static = TrussFEA.static_analysis("path/to/your_truss.txt")
static.node_displacement   # nond-length vector of [ux, uy, uz] per node
```

## Input file format

The input is a tab-separated text file with five sections, each introduced
by a free-text title line (see `examples/72_bar_truss/data/72_bar_truss.txt`
for a complete example):

1. **Coordinates of Nodes** — one row per node:
   `Node, x, y, z, R, R2, P, teta1, teta2, teta3, settlement_x, settlement_y, settlement_z, Mass`
   - `R`: support code (`0` free, `1` fixed, `2` multipoint constraint)
   - `R2`: constraint subtype when `R == 2` (`1` = constrained to a plane, `2` = constrained to a line)
   - `P`, `teta1..3`: magnitude and direction cosines (as angles, degrees) of an applied nodal force
2. **Member first node** — one row per member:
   `Member, first_node, extreme_node, A, E, alfa, temperature, initial_strain`
3. **If you have roller support** — unused placeholder section (no data rows)
4. **If your support can move in the plane** — one row per plane-constrained node:
   `Node, a, b, c` (plane equation `a*x + b*y + c*z = d`)
5. **If your support can move along a line** — one row per line-constrained node:
   `Node, a, b, c, a', b', c'` (intersection of two planes)

## Adding more examples

See [`examples/README.md`](examples/README.md).

## License

MIT — see [LICENSE](LICENSE).
