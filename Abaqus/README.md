# Abaqus

Notes, models and Python scripts for finite-element analysis in Abaqus.

## Contents

| Folder | What it contains |
|---|---|
| [`Fundamentals/`](Fundamentals) | Notes on stress and strain measures in Abaqus (`Abaqus_StressStrain_Notes.pdf`, LaTeX source) with the 3D plate models used in them (`.cae` and `.jnl`, displacement and force control). |
| [`Fundamentals/PlaneStress_ReactionForce/`](Fundamentals/PlaneStress_ReactionForce) | An open question: under large deformation, the reaction force of a plane-stress model does not match stress × deformed area. The input file, the question as posted on ResearchGate, and prepared follow-up tests. |
| [`Fundamentals/SimpleShear_Models/`](Fundamentals/SimpleShear_Models) | Five simple-shear input files (elastic, plastic and neo-Hookean; small and large shear; coupling and node-set loading). |
| [`Scripting/`](Scripting) | Abaqus Python scripting: building models from parameters, running jobs in batch mode, extracting results from the ODB, and parameter sweeps. |

## Requirements

- Abaqus/CAE (the models were made with Abaqus/CAE 2022).
- Python 3 for the runner scripts in `Scripting/`.
- A LaTeX distribution to rebuild `Fundamentals/Abaqus_StressStrain_Notes.pdf` from its source (optional).

Abaqus output files (`.odb`, `.msg`, `.sta`, `.dat`, …) are not stored in this repository.
