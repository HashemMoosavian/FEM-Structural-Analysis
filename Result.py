import os
import subprocess

# Define the path to your Abaqus Python executable and script
abaqus_path = r"C:\SIMULIA\Commands\abaqus.bat"  # Ensure this path is correct
script_path = r"read_odb.py"  # Ensure this path is correct

# Command to run Abaqus Python and execute the ODB reading script
command = f'"{abaqus_path}" python "{script_path}"'

# Run the command
try:
    print("Starting ODB file processing...")
    subprocess.run(command, check=True, shell=True)
    print("ODB file processing completed successfully.")
except subprocess.CalledProcessError as e:
    print(f"Error: ODB file processing failed with return code {e.returncode}.")
except Exception as e:
    print(f"An unexpected error occurred: {e}")