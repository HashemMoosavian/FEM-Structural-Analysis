# MATLAB: truss, frame and plasticity codes

Finite-element codes written in MATLAB during my earlier studies: linear-elastic analysis of 2D and 3D trusses
and frames (with input files for textbook problems from Bhatti, *Fundamental Finite Element Analysis and Applications*),
a 2D truss with nonlinear material, and a Drucker–Prager plasticity model.

The code is kept as originally written. The 3D truss solver was later rewritten and extended in Julia, with
tests: see [`../Truss3D`](../Truss3D).

## Contents

| Folder | Main script | What it does |
|---|---|---|
| [`truss-2D/`](truss-2D) | `truss.m` | 2D truss: displacements and member stresses under nodal loads, support settlements, temperature change and initial strain; pinned and inclined-roller supports |
| [`truss-3D/`](truss-3D) | `truss3.m` | 3D truss, same load types; fixed supports and rollers that move in a plane or along a line |
| [`truss-material-nonlinear/`](truss-material-nonlinear) | `Truss_MN.m` | 2D truss with a bilinear stress–strain law (`MNonLin_Eval.m`: E = 200 GPa up to 150 MPa, then 9.52 GPa), solved in load increments |
| [`frame-2D/`](frame-2D) | `frame.m` | 2D frame: nodal forces and moments, uniform member loads, settlements and support rotations, internal hinges; fixed, simple, roller and shear-free supports |
| [`frame-3D/`](frame-3D) | `frame3.m` | 3D frame with member orientation from a third node, distributed member loads, settlements and rotations |
| [`drucker-prager/`](drucker-prager) | `DruckerPrager.m` | Drucker–Prager plasticity with hardening, single element in drained simple shear (modified Euler integration) |

Supporting functions in each folder: `K_evaluate*.m` (global stiffness), `P_evaluate*.m` (load vector),
`modif*.m` (boundary conditions), `str*.m` (member stresses or forces).

## How to run

1. In MATLAB, change to the folder of the code you want to run.
2. Open the main script and set the input file in the `fopen('...')` line near the top, for example
   `fopen('Problem4-6_Bhatti.txt')` in `truss.m`.
3. Run the script. Results (displacement vector `U`, member stresses, and so on) are left in the workspace.

## Input files

Each input file is a tab-separated table. Its header lines describe the columns, and the codes skip those
header lines when reading.

| Folder | Input files | Node columns |
|---|---|---|
| `truss-2D` | `Problem4-1_Bhatti.txt` … `Problem4-6_Bhatti.txt`, `input.txt`, `input1.txt`, `1.txt`, `10_bar_plane_truss/input.txt` | Node, x, y, R1, R2, P, teta, settle(x), settle(y) |
| `truss-3D` | `example1_Bhatti.txt`, `Problem4-7_Bhatti.txt`, `Problem4-8_Bhatti.txt`, `input3.txt`, `input3-25.txt`, `input3-25-2.txt`, `7.txt` (735 nodes) | Node, x, y, z, R, R2, P, teta1–3, settlement(x, y, z) |
| `truss-material-nonlinear` | `input.txt` | as `truss-2D` |
| `frame-2D` | `Example4-10_Bhatti.txt`, `Example4-11_Bhatti.txt`, `Problem4-29…31_Bhatti.txt` (and `_symmetry` versions), `1.txt` | Node, x, y, R1, R2, P, teta, M, settle(x), settle(y), support rotation, Hinge |
| `frame-3D` | `Example4-14_Bhatti.txt`, `Problem4-39_Bhatti.txt`, `Problem4-40_Bhatti.txt` | Node, x, y, z, R, R2, P, teta1–3, Mx, My, Mz, settlement(x, y, z), rotation(x, y, z) |

Member rows give the end nodes, section properties (A, E, and for frames I, G, J) and member loads (temperature,
initial strain, distributed loads). `10_bar_plane_truss/model.png` shows the classic 10-bar plane truss.

## Known issues

Found while porting the 3D truss code to Julia (fixed there, not here):

- **Temperature and initial-strain loads (truss).** In `P_evaluate3.m` the equivalent force at a member's first
  node is `[-c; -s; m]·E·A·ε0`. The z-component should be `-m`.
- **Rollers along a line (3D truss).** `modif3.m` adds one constraint equation using the first plane only;
  a line needs one equation for each of its two planes. Plane and line rollers also count their constraint rows
  separately (`jj`, `kk`), so a model with both kinds overwrites rows.
- `Truss_MN.m` states its own limits in its header: no temperature or initial strain, no roller supports with
  settlement, no unloading.
