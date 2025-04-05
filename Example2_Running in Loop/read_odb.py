from odbAccess import *
from abaqusConstants import *
import os

# Get the current working directory
current_dir = os.getcwd()

# Specify the ODB file name (assuming it's in the current folder)
odb_name = 'Tensile_Test.odb'  # Replace with your ODB file name
odb_path = os.path.join(current_dir, odb_name)

# Open the ODB file
odb = openOdb(path=odb_path)

# Access the step by name
step_name = 'Tensile_Step'  # Replace 'Step-1' with your actual step name
step = odb.steps[step_name]

# Access the node set by name
node_set_name = 'ASSEMBLY_TOP_COUPLING_REFERENCE_POINT'
node_set = odb.rootAssembly.nodeSets[node_set_name]

# Initialize a list to store RF2 values for all time steps
rf2_values_all_steps = []

# Loop through all frames in the step
for frame in step.frames:
    # Extract RF (reaction forces) field output for the current frame
    rf_field_output = frame.fieldOutputs['RF']
    
    # Extract the RF vector for the reference node
    rf_data = rf_field_output.getSubset(region=node_set).values[0].data  # RF vector
    rf2 = rf_data[1]  # Extract RF2 (reaction force in Y-direction)
    
    # Append RF2 value and corresponding time to the list
    rf2_values_all_steps.append((frame.frameValue, rf2))

# Print RF2 values for all time steps
print("RF2 values for all time steps:")
for time, rf2 in rf2_values_all_steps:
    print("Time: {}, RF2: {}".format(time, rf2))

# Close the ODB file
odb.close()