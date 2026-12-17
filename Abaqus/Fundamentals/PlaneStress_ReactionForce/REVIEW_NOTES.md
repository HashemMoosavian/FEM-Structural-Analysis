# Review notes: a candidate explanation to test

> Added in December 2026 as an AI-assisted review suggestion (Claude). It is **not part of the original question**
> or of the notes in `Fundamentals/`, and it has **not been confirmed** in Abaqus. It is a hypothesis to check with
> the tests listed in the [README](README.md).

## The size of the difference

Using the numbers in the question, with stretches λ₂ = 50/40 = 1.25 (along y) and λ₁ = (80 − 4.341)/80 = 0.9457
(lateral; λ₁ = λ₂^−ν, i.e. ν acting on logarithmic strain):

| Thickness rule | Current thickness | Width × thickness | S22 × area |
|---|---|---|---|
| A – thickness follows the material, t = 3·λ₁ | 2.837 | 214.66 | 9.5801×10¹⁰ (equals the 3D result) |
| B – volume kept constant, t = 3 / (λ₁λ₂) | 2.538 | 192.00 | 8.5687×10¹⁰ (equals the plane-stress result) |

- RF(plane stress) / S22 = 8.5687×10¹⁰ / 4.463×10⁸ = 191.99, which matches rule B (192.00).
- RF(plane stress) / RF(3D) = 0.8944 = λ₁².

## Candidate explanation

The plane-stress stress output follows the material (ν = 0.25), but the reaction force corresponds exactly to a
thickness updated as if the material were incompressible (ν = 0.5). One possibility is that the thickness change
used to integrate the internal forces of plane-stress elements does not follow the material's Poisson's ratio
(compare the "section Poisson's ratio" used for the thickness change of shells and membranes). This has not been
checked against the Abaqus documentation.

## Predicted outcome of the tests

From `check_numbers.py` (no Abaqus needed: `python3 check_numbers.py`):

| Test | S22 | STH if rule A | STH if rule B | RF if rule A | RF if rule B |
|---|---|---|---|---|---|
| 1 – original + STH | 4.463×10⁸ | 2.837 | **2.538** | 9.580×10¹⁰ | 8.569×10¹⁰ |
| 2 – ν = 0.4999 | 4.463×10⁸ | 2.683 | 2.683 | 8.569×10¹⁰ | 8.569×10¹⁰ |
| 3 – NLGEOM off | 5.000×10⁸ | 3 | 3 | 1.200×10¹¹ | 1.200×10¹¹ |

Test 1 decides between the two rules. Tests 2 and 3 are controls: both rules should give the same result there.

## Possible follow-up for the ResearchGate thread (once test 1 is run)

> The ratio RF(plane stress)/RF(expected) = 0.8944 = λ₁². The reaction force corresponds exactly to a current
> thickness t = t₀/(λ₁λ₂) = 2.538 (volume-preserving), whereas the material (ν = 0.25) gives t = t₀λ₁ = 2.837.
> Is the thickness update of plane-stress elements under NLGEOM independent of the material's Poisson's ratio,
> and is there a setting that controls it?
