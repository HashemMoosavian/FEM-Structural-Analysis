# Abaqus Python scripting

This project deals with the Python scripting of Abaqus. It aims to generate different geometries by programming,
run the analyses in batch mode (without the GUI), and extract the results automatically.

## Examples

| Folder | What it does |
|---|---|
| `Example1/` | 2D plate with a central hole in tension. One run, end to end: `config.json` → model → job → reaction force → `result.json`. |
| `Example2_Running in Loop/` | Example 1 extended: a 3D version of the plate (`plate_hole3D.py`) and a parameter sweep over the plate length L (`run_sweep.py`). |
| `Example3/` | 3D plate without a hole, loaded through a reference point. A compact script close to what Abaqus/CAE records. |

### Example 1: one run

| File | Role |
|---|---|
| `config.json` | parameters: L, H, R0 (hole radius), E, ν |
| `plate_hole2D.py` | builds the model (part, material, section, supports, coupling, mesh) and submits the job; run inside Abaqus/CAE |
| `read_odb.py` | reads the reaction force RF2 of the top reference point at every frame; run with `abaqus python` |
| `run_batch.py` | runs the two scripts above in sequence and writes `result.json` (U2–RF2 curve and the parameters) |
| `result.json` | example output |

### Example 2: running in a loop

Same files as Example 1, plus:

| File | Role |
|---|---|
| `plate_hole3D.py` | 3D version with thickness `d` |
| `executables.json` | paths to Python and Abaqus, and which model script `run_batch.py` runs (`Main`) |
| `run_sweep.py` | writes a new `config.json` for each L, calls `run_batch.py`, and collects all runs in `sweep_results.json` |
| `sweep_results.json`, `sweep_results3D.json` | sweep outputs (2D and 3D); see the note below |

## How to run

Requires Abaqus (`abaqus cae` and `abaqus python`) and Python 3 for the runner scripts.

1. Edit `config.json` with the parameters you want.
2. In Example 2, edit `executables.json`: `"python"` and `"abaqus"` are the commands or full paths on your
   machine (for example `C:/SIMULIA/Commands/abaqus.bat`), and `"Main"` is `plate_hole2D.py` or `plate_hole3D.py`.
3. Run `python run_batch.py` for one run, or `python run_sweep.py` for the sweep (Example 2).

The model scripts can also be run directly in Abaqus/CAE (**File → Run Script**). They read `config.json` if it is
in the working directory; otherwise they use the default values written at the top of the script
(L = 50, H = 25, R0 = 2, E = 2×10⁹, ν = 0.25, d = 1).

**Units.** Abaqus has no built-in units. The scripts give lengths in mm and E = 2×10⁹, so the reaction force is in
(units of E) × mm².

## Note on the existing results

Before December 2026 the model scripts loaded `config.json` but then replaced the values with hardcoded ones
(L = 50, H = 25, R0 = 2, E = 2×10⁹, ν = 0.25). As a result:

- `Example1/result.json` lists L = 66, H = 28.75, R0 = 4.2, but the model was built with L = 50, H = 25, R0 = 2.
- The sweeps in `sweep_results.json` and `sweep_results3D.json` give the same reaction force for L = 50, 40 and 30,
  because every run used the same geometry.

The scripts now use `config.json` when it is present and fall back to the hardcoded values otherwise.
The stored results have not been regenerated yet.

## Next steps

- [ ] Rerun `Example1` and both sweeps in `Example2` (2D and 3D), and replace the stored results.
- [ ] Plot the force–displacement curves and the stiffness against L from the new sweep results.
- [ ] Replace the recorded face and edge selections (`getSequenceFromMask`, `edges[11]`) with coordinate-based
      selections (`findAt`, `getByBoundingBox`, as in `plate_hole3D.py`), so the scripts keep working when the geometry changes.
