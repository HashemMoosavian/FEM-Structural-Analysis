import subprocess
import json
import os
from datetime import datetime

script_dir = os.path.dirname(os.path.abspath(__file__))
os.chdir(script_dir)

# =================================================================
# 1. Load Parameters from config.json
# =================================================================
try:
    with open('config.json') as f:
        params = json.load(f)
    
    # Extract all parameters with the same names used in plate_hole2D.py
    params = {
        'L': params['L'],
        'H': params['H'],
        'R0': params['R0'],
        'E': params['E'],
        'nu': params['nu'],
        'disp_factor': 0.01,  # Default value from plate_hole2D.py
        'mesh_frac': 0.05     # Default value from plate_hole2D.py
    }
    print("Loaded parameters from config.json")
except Exception as e:
    print(f"Error loading config.json: {e}")
    exit(1)

# =================================================================
# 2. Run Abaqus Simulation (plate_hole2D.py)
# =================================================================
with open("executables.json") as f:
    paths = json.load(f)
abaqus_path = paths["abaqus"]
script_path = paths["Main"]


try:
    print("\nStarting Abaqus simulation...")
    subprocess.run(
        f'"{abaqus_path}" cae noGUI="{script_path}"',
        check=True,
        shell=True
    )
    print("Simulation completed successfully")
except subprocess.CalledProcessError as e:
    print(f"Simulation failed with error code {e.returncode}")
    exit(1)
except Exception as e:
    print(f"Unexpected error: {e}")
    exit(1)

# =================================================================
# 3. Process ODB Results (read_odb.py)
# =================================================================
script_path = r"read_odb.py"

try:
    print("\nExtracting RF2 results...")
    result = subprocess.run(
        f'"{abaqus_path}" python "{script_path}"',
        check=True,
        shell=True,
        capture_output=True,
        text=True
    )
    
    # Parse RF2 results from the output
    rf2_data = []
    for line in result.stdout.splitlines():
        if line.startswith("Time:"):
            time = float(line.split(",")[0].split(":")[1].strip())
            rf2 = float(line.split(",")[1].split(":")[1].strip())
            U2 = time * params['disp_factor'] * params['H']
            rf2_data.append({"U2": U2, "RF2": rf2})
    
    print(f"Extracted {len(rf2_data)} time steps")
except Exception as e:
    print(f"Failed to process ODB results: {e}")
    exit(1)


# =================================================================
# 4. Save Combined Results to JSON
# =================================================================
result_data = {
    "simulation_parameters": params,
    "rf2_results": rf2_data,
    "metadata": {
        "timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "status": "success"
    }
}

# Save to JSON (overwrites existing file)
with open("result.json", "w") as f:
    json.dump(result_data, f, indent=4)

print("\nFinal results saved to result.json")
print("="*50)
print("Simulation Summary:")
print(f"- Geometry: L={params['L']}, H={params['H']}, R0={params['R0']}")
print(f"- Material: E={params['E']:.2e}, nu={params['nu']}")
print(f"- Results: {len(rf2_data)} time steps recorded")
print("="*50)



# =================================================================
# 5. Cleanup Temporary Files (ADD THIS)
# =================================================================
import glob

files_to_delete = [
    "Tensile_Test*",
    "abaqus.rpy"
]

for pattern in files_to_delete:
    for file_path in glob.glob(pattern):
        try:
            os.remove(file_path)
        except Exception as e:
            print(f"Failed to delete {file_path}: {e}")