# Plane-stress reaction force under large deformation (NLGEOM)

**Status:** open question, posted on ResearchGate. Follow-up tests are prepared but not yet run.

This folder accompanies the stress–strain notes in `Fundamentals/` (`Abaqus_StressStrain_Notes.pdf`) and records
an inconsistency found in the reaction force of plane-stress elements under large deformation.

## The question (as posted on ResearchGate)

> I have modeled a plane stress plate in Abaqus with the following properties:
>
> * Height (H): 40
> * Length (L): 80
> * Thickness (d): 3
> * Elastic Modulus (E): 2×10^9
> * Poisson's Ratio (ν): 0.25
>
> A large displacement of Delta = 10 was applied to the upper edge with *NLGEOM=ON to include geometric nonlinearity. The deformation is homogeneous (all points of the plate have the same deformation), and the computed stress S11=0 and S22=4.463×10^8 matches the 3D model results exactly, which suggests the stress computation is reliable.
> However, the reaction force from the 2D plane stress model is 8.5687×10^10, while the expected value (based on S22×deformed area; deformed area = (80 - 4.341)(3 - 0.1628)) is 9.5801×10^10 (This is also verified by using the 3D model).
> I also tested with a modified thickness of 1, which did not resolve the discrepancy.
> Has anyone encountered this kind of inconsistency in Abaqus for plane stress elements under large deformation? Is there a known limitation or a setup detail I may be overlooking?
> Note: The plane strain model with the same setup gives the correct reaction force (S22×deformed area), albeit different from 3D model.
> PS: I have attached my input file for review.
> Any insights or suggestions would be greatly appreciated!

## Model

`model/plate2d-PlaneStress_UniformDisp.inp` is the input file attached to the post (Abaqus/CAE 2022):

| Item | Value |
|---|---|
| Plate | L = 80 (x), H = 40 (y), thickness 3 |
| Material | linear elastic, E = 2×10⁹, ν = 0.25 |
| Elements | CPS4R (plane stress), 20 × 10 mesh |
| Supports | bottom edge u₂ = 0; bottom-left corner u₁ = u₂ = 0 |
| Loading | top edge coupled to a reference point (distributing coupling); reference point displaced Δ = 10 in y |
| Step | static, NLGEOM = YES |

## Next steps (when Abaqus is available)

The files in `tests/` are copies of the original model. Each changes only the lines named below, and each also
requests `STH` (current section thickness) as element output.

| # | File | Change |
|---|---|---|
| 1 | `tests/test1_STH_output.inp` | original model + STH output |
| 2 | `tests/test2_nu0p4999.inp` | ν = 0.4999 |
| 3 | `tests/test3_nlgeom_off.inp` | NLGEOM = NO |

- [ ] Run test 1 and compare the current thickness (STH) with the thickness of the 3D model (3 − 0.1628 = 2.8372).
      If STH is not available for CPS4R, use LE33 or E33 instead.
- [ ] Run test 2 and compare the 2D reaction force with a 3D model at the same ν.
- [ ] Run test 3 as the small-deformation baseline.
- [ ] In the ODB, check the ratio of the reaction force to S22 × deformed area at every increment, not only at the end of the step.
- [ ] Search the Abaqus documentation for how plane-stress elements update the thickness under NLGEOM.
- [ ] Record the outcome here and reply to the ResearchGate thread.

A candidate explanation to test, with predicted values for each test, is in [`REVIEW_NOTES.md`](REVIEW_NOTES.md).
It was added later as a review suggestion and is not part of the original question.

## Files

```
model/plate2d-PlaneStress_UniformDisp.inp   input file attached to the ResearchGate post (unchanged)
tests/test1_STH_output.inp                 + STH output
tests/test2_nu0p4999.inp                   + ν = 0.4999, STH output
tests/test3_nlgeom_off.inp                 + NLGEOM off, STH output
REVIEW_NOTES.md                            candidate explanation and predictions (review, 2026)
check_numbers.py                           reproduces the calculations in REVIEW_NOTES.md
```
