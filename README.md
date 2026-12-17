# FEM Structural Analysis

Finite-element analysis of structures and solids: commercial software (Abaqus), and solvers written from
scratch in Julia and MATLAB.

| Folder | Tools | What it is |
|---|---|---|
| [`Abaqus/`](Abaqus) | Abaqus/CAE, Python | Notes on stress and strain measures under small and large deformation, simple-shear models, an open question on plane-stress reaction forces, and Abaqus Python scripting (parametric models, batch runs, ODB post-processing, parameter sweeps). |
| [`Truss3D/`](Truss3D) | Julia | `TrussFEA.jl`: a small finite-element package for static and modal analysis of 3D trusses, with the 72-bar truss as an example. Tested and run on GitHub Actions. |
| [`PlateWithHoles/`](PlateWithHoles) | Julia, Gmsh | Plane-stress FEM of plates with multiple circular holes, verified against Kirsch and dilute-hole theory, for generating stress–strain datasets under uniaxial, biaxial and shear loading. |
| [`MATLAB/`](MATLAB) | MATLAB | Earlier codes: 2D and 3D truss and frame analysis (with inputs for Bhatti textbook problems), a truss with nonlinear material, and a Drucker–Prager plasticity model. |

Each folder has its own README with details and instructions.
