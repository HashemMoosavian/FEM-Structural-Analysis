# Simple shear models: elastic, plastic and hyperelastic

Five Abaqus input files (Abaqus/CAE 2022) for simple shear of a square, used to study stress and strain
measures under small and large deformation, alongside the uniaxial-tension notes in `Fundamentals/`.
The input files are unchanged copies of the original models. No results (`.odb`) are stored.

## Common setup

| Item | Value |
|---|---|
| Geometry | unit square, 0 ≤ x ≤ 1, 0 ≤ y ≤ 1, plane stress, thickness 0.01 |
| Mesh | 10 × 10 CPS4R elements |
| Bottom edge | fixed: u₁ = u₂ = 0 |
| Top edge | moved in x by the applied displacement, with u₂ = 0 |
| Step | static, NLGEOM = YES |

The top edge is driven in one of two ways:
- **coupling**: the top edge is tied to a reference point at (0.5, 1) by a kinematic coupling, and the displacement is applied to the reference point (its u₂ and rotation are held at zero);
- **nodeset**: the displacement is applied directly to the nodes of the top edge.

## Models

| File | Material | Applied shear displacement | Top edge driven by | Original folder name |
|---|---|---|---|---|
| `elastic_shear0.2_coupling.inp` | linear elastic, E = 2×10¹¹, ν = 0.3 | 0.2 | coupling | `Elastic small-C` |
| `elastic_shear1.0_coupling.inp` | linear elastic, E = 2×10¹¹, ν = 0.3 | 1.0 | coupling | `Elastic Large_C` |
| `elastic_shear0.2_nodeset.inp` | linear elastic, E = 2×10¹¹, ν = 0.3 | 0.2 | nodeset | `Elastic Small_S` |
| `plastic_shear1.0_coupling.inp` | elastic + plastic, yield 3.5×10⁸ (nearly perfectly plastic) | 1.0 | coupling | `Plastic Large_C` |
| `neohookean_shear1.0_coupling.inp` | neo-Hookean hyperelastic from uniaxial test data, ν = 0.5 | 1.0 | coupling | `HyperElastic small-C` (the applied displacement is 1.0) |

## Next steps (when Abaqus is available)

- [ ] Run each model and extract S12, LE12 and NE12 at the reference point or the top edge, together with the reaction force RF1.
- [ ] Compare the coupling and nodeset versions at the same displacement (0.2).
- [ ] Compare small (0.2) and large (1.0) shear for the elastic material, as in the uniaxial notes.
- [ ] Add the results and plots to this folder.
