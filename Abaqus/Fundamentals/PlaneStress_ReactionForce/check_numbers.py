"""Reproduce the calculations in REVIEW_NOTES.md (review, 2026) and predict the outcome of each test.

Homogeneous uniaxial stretch of an isotropic elastic plate, Abaqus-style hypoelastic law
(Cauchy stress = E * logarithmic strain, lateral log strain = -nu * axial log strain).

Two hypotheses for the thickness that plane-stress elements use to integrate the reaction force:
  A) thickness follows the material:     t = t0 * lambda1             (same as the 3D model)
  B) thickness keeps the volume constant: t = t0 / (lambda1 * lambda2)  (incompressible update)

Run:  python3 check_numbers.py
"""
import math

E, L0, H0, t0, delta = 2e9, 80.0, 40.0, 3.0, 10.0

# Results reported by Abaqus for the original model (nu = 0.25, NLGEOM on)
RF_PLANE_STRESS = 8.5687e10
RF_3D = 9.5801e10
S22_ABAQUS = 4.463e8
U1_ABAQUS = -4.341


def predict(nu, nlgeom=True):
    lam2 = (H0 + delta) / H0
    if not nlgeom:
        s22 = E * delta / H0
        return dict(S22=s22, RF_A=s22 * L0 * t0, RF_B=s22 * L0 * t0, t_A=t0, t_B=t0, width=L0)
    le22 = math.log(lam2)
    lam1 = math.exp(-nu * le22)
    s22 = E * le22
    width = L0 * lam1
    t_a = t0 * lam1
    t_b = t0 / (lam1 * lam2)
    return dict(S22=s22, width=width, t_A=t_a, t_B=t_b, RF_A=s22 * width * t_a, RF_B=s22 * width * t_b,
                lam1=lam1, lam2=lam2)


def main():
    p = predict(0.25)
    print("Original model (nu = 0.25, NLGEOM on)")
    print(f"  lambda2 = {p['lam2']:.4f}, lambda1 = {p['lam1']:.4f} -> U1 = {L0 * (p['lam1'] - 1):.3f} (Abaqus {U1_ABAQUS})")
    print(f"  S22 = E ln(lambda2) = {p['S22']:.4e} (Abaqus {S22_ABAQUS:.4e})")
    print(f"  RF / S22 from Abaqus, plane stress = {RF_PLANE_STRESS / S22_ABAQUS:.2f}")
    print(f"  width x thickness, A) t = {p['t_A']:.3f}: {p['width'] * p['t_A']:.2f}   -> RF = {p['RF_A']:.4e} (3D model {RF_3D:.4e})")
    print(f"  width x thickness, B) t = {p['t_B']:.3f}: {p['width'] * p['t_B']:.2f}   -> RF = {p['RF_B']:.4e} (plane stress {RF_PLANE_STRESS:.4e})")
    print(f"  RF(plane stress)/RF(3D) = {RF_PLANE_STRESS / RF_3D:.4f};  lambda1^2 = {p['lam1'] ** 2:.4f}")
    print()
    print("Predictions for the tests (A = thickness follows material, B = volume-preserving thickness)")
    for name, nu, nl in [("test1_STH_output   (nu=0.25,   NLGEOM on) ", 0.25, True),
                         ("test2_nu0p4999     (nu=0.4999, NLGEOM on) ", 0.4999, True),
                         ("test3_nlgeom_off   (nu=0.25,   NLGEOM off)", 0.25, False)]:
        q = predict(nu, nl)
        print(f"  {name}: S22 = {q['S22']:.4e} | STH: A {q['t_A']:.4f}, B {q['t_B']:.4f} | "
              f"RF: A {q['RF_A']:.4e}, B {q['RF_B']:.4e}")


if __name__ == "__main__":
    main()
