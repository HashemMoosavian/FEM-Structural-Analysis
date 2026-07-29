import json
import os
import subprocess
from datetime import datetime
import shutil

script_dir = os.path.dirname(os.path.abspath(__file__))
os.chdir(script_dir)


with open("executables.json") as f:
    paths = json.load(f)
python_exe = paths["python"]

# =================================================================
# 1. Parameter Sweep Configuration
# =================================================================
L_values = [50, 40, 30]  # -10%, baseline, +10%
base_config = {
    "H": 25,
    "R0": 2,
    "E": 2.0e9,
    "nu": 0.25,
    "d" : 1
}

# =================================================================
# 2. Initialize Results
# =================================================================
sweep_results = []
backup_count = 0

# =================================================================
# 3. Run Parameter Sweep
# =================================================================
for L in L_values:
    print(f"\n{'='*50}")
    print(f"Running simulation for L = {L} mm")
    print(f"{'='*50}")
    
    # Create config file
    config = {"L": L, **base_config}
    with open('config.json', 'w') as f:
        json.dump(config, f, indent=4)
    
    # Backup existing result.json if exists
    # if os.path.exists('result.json'):
    #     backup_file = f"result_backup_{backup_count}.json"
    #     shutil.copy2('result.json', backup_file)
    #     backup_count += 1
    
    # Run simulation using existing run_batch.py
    try:
        subprocess.run(f'"{python_exe}" run_batch.py', check=True, shell=True)
        
        # Load and store results
        with open('result.json', 'r') as f:
            result = json.load(f)
            sweep_results.append(result)
        
        print(f"✓ Successfully completed L = {L} mm")
    
    except subprocess.CalledProcessError as e:
        print(f"✗ Failed for L = {L} mm: {e}")
        continue

# =================================================================
# 4. Save Sweep Results
# =================================================================
with open('sweep_results.json', 'w') as f:
    json.dump(sweep_results, f, indent=4)

print("\n" + "="*50)
print("Parameter sweep completed")
print(f"Tested {len(sweep_results)} configurations")
print(f"Results saved to sweep_results.json")
print("="*50)

# =================================================================
# 5. Restore Original Config (Optional)
# =================================================================
# Uncomment if you want to restore the original config after sweep
# with open('config.json', 'w') as f:
#     json.dump({"L": 60.0, **base_config}, f, indent=4)