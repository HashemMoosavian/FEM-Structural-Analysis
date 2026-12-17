# PlateWithHoles.jl

Plane-stress finite element analysis of a plate with multiple circular holes, built to generate large datasets
of the plate's overall stress–strain response under uniaxial, biaxial and simple-shear loading, as a function of
the hole positions and radii. The goal is to train a neural-network surrogate, or to find a closed-form
expression, for the effective behaviour of perforated plates.

![Mesh and stress field of a plate with five holes](docs/example.png)

## Method

| Item | Choice |
|---|---|
| Model | 2D, plane stress, linear elastic, infinitesimal strain |
| Geometry | rectangle `[-W/2, W/2] × [-H/2, H/2]` minus circular holes (non-overlapping, kept away from the edges) |
| Mesh | Gmsh (via Gmsh.jl), 6-node quadratic triangles; element size `h_hole` on the holes, growing to `h_far` away from them |
| Solver | sparse assembly, 6-point Gauss integration, sparse Cholesky |
| Output | plate-averaged stress `σ̄` and strain `ε̄` (2×2 tensors) over the whole `W × H` area, from boundary reactions and displacements (Hill's averaging theorems) |

### Load cases

All loads are prescribed edge displacements with strain amplitude `ε` (default 10⁻³). The response is linear,
so any other amplitude follows by scaling.

| Case | Boundary conditions | Plate without holes |
|---|---|---|
| `uniaxial_x` | left `ux = 0`, right `ux = εW`, top and bottom free | σ̄xx = E ε |
| `uniaxial_y` | bottom `uy = 0`, top `uy = εH`, sides free | σ̄yy = E ε |
| `biaxial` | rollers on all edges, stretched by `ε` in x and y | σ̄xx = σ̄yy = E ε / (1 − ν) |
| `simple_shear` | all edges follow `u = (ε (y + H/2), 0)` (γ = ε) | σ̄xy = G γ |

## Verification against the theory of elasticity

Reproduce with `julia --project=. scripts/verify_kirsch.jl` and `scripts/verify_dilute.jl`.

**1. Plate without holes:** every load case reproduces the exact solution above to machine precision (~10⁻¹⁸).

**2. Kirsch solution.** One hole of radius `a` in a plate with W/a = 40, uniaxial tension. Stress concentration
at (0, a) and maximum error of the stress field for a ≤ r ≤ 4a, relative to σ∞:

| Elements around the hole | Nodes | σxx(0, a)/σ∞ | σyy(a, 0)/σ∞ | Field error |
|---|---|---|---|---|
| 16 | 3,128 | 2.788 | −0.895 | 22.7 % |
| 32 | 4,428 | 2.951 | −0.966 | 7.2 % |
| 64 | 6,360 | 2.990 | −0.989 | 2.0 % |
| 128 | 9,447 | 3.000 | −0.999 | 1.2 % |
| Kirsch (infinite plate) | | 3 | −1 | |

The remaining ~1 % comes mostly from the finite width (Heywood's correction for d/W = 0.05 gives Kt = 3.008).

**3. Dilute limit of the effective moduli.** For small porosity `f`, non-interacting circular holes in plane
stress give E/(1+3f), ν_eff = (ν+f)/(1+3f), 1/G_eff = 1/G + 8f/E and a biaxial modulus E/(1−ν+2f). Change from
the solid plate (E = 1, ν = 0.3), one central hole, 64 elements around the hole:

| a | f | ΔE FEM | ΔE theory | ΔG FEM | ΔG theory | Δbiaxial FEM | Δbiaxial theory |
|---|---|---|---|---|---|---|---|
| 0.01 | 0.00031 | 0.000942 | 0.000942 | 0.000371 | 0.000371 | 0.001282 | 0.001281 |
| 0.02 | 0.00126 | 0.003759 | 0.003756 | 0.001481 | 0.001481 | 0.005117 | 0.005111 |
| 0.04 | 0.00503 | 0.014915 | 0.014856 | 0.005850 | 0.005858 | 0.020327 | 0.020226 |
| 0.08 | 0.02011 | 0.057757 | 0.056887 | 0.022312 | 0.022408 | 0.079111 | 0.077608 |

FEM and theory agree to 3–4 digits for small holes. The difference grows with `f`, as expected for a theory
that is first-order in `f` and assumes an infinite plate.

**4. Mesh convergence of the effective moduli** (a = 0.05): E_eff = 0.976897, 0.976845, 0.976838, 0.976838 for
16, 32, 64, 128 elements around the hole. Averaged quantities converge much faster than local stresses, so
48 elements around the smallest hole is the default for datasets.

**5. Symmetry:** four identical holes in a square-symmetric layout give the same σ̄xx under `uniaxial_x` as
σ̄yy under `uniaxial_y`, to 2×10⁻⁸.

## Usage

```julia
using PlateWithHoles

holes = [Hole(-0.12, 0.10, 0.05), Hole(0.10, 0.12, 0.035)]
mat   = Material(1.0, 0.3)
mesh  = mesh_plate(1.0, 1.0, holes; n_circ = 48, h_far = 0.05)
for r in run_all_load_cases(mesh, mat)
    println(r.case, "  σ̄ = ", r.σ, "  ε̄ = ", r.ε)
end
```

Generate a dataset (one CSV row per random layout; all four load cases per row):

```bash
julia --project=. --threads=auto scripts/generate_dataset.jl 1000 data/dataset.csv 1
```

Settings such as plate size, hole count and radii, minimum ligament, edge margin and mesh density are at the top
of `scripts/generate_dataset.jl`. Each CSV row has:

- `sample`, `n_holes`, `porosity`, `n_nodes`
- `x_k`, `y_k`, `r_k` for each hole (empty when a layout has fewer holes)
- for each load case: `<case>_eps_xx`, `_eps_yy`, `_eps_xy` (tensor shear strain) and `<case>_sig_xx`, `_sig_yy`,
  `_sig_xy`

**Performance** (10-core laptop): about 1 s per sample for all four load cases with 5 holes (~30,000 nodes);
0.56 s per sample when generating in parallel. Meshing runs one plate at a time because Gmsh is not thread-safe.

## Tests

```bash
julia --project=. -e 'using Pkg; Pkg.test()'
```

26 tests cover the geometry checks, the exact no-hole solution, Kirsch, the dilute limit, symmetry and the CSV
writer. They run on GitHub Actions for every change to `PlateWithHoles/`.

**Julia installation:** use the official Julia build (`juliaup`). Homebrew's `julia` formula links its own OpenMP
library, which conflicts with the one shipped with Gmsh and aborts on the first mesh.

## Next steps

- [ ] Compare with Abaqus results for the same hole layouts.
- [ ] Generate the training dataset; choose the hole statistics (number, radii, minimum ligament) for the target application.
- [ ] Train a neural-network surrogate for σ̄ as a function of the hole layout, and look for closed-form fits
      (for example, interaction corrections to the dilute formulas).
