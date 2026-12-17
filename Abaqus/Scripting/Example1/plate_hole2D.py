# -*- coding: mbcs -*-
"""
2D Plate Uniaxial Tensile Test Simulation with Central Hole
Script for ABAQUS/CAE
"""

# ======================
# LOAD CONFIGURATION
# ======================
import json
import os

# Default parameters, used when the script is run directly in Abaqus/CAE without a config.json
params = {'L': 50.0, 'H': 25.0, 'R0': 2.0, 'E': 2e9, 'nu': 0.25}

# Values in config.json (written by run_batch.py / run_sweep.py) override the defaults
if os.path.exists('config.json'):
    with open('config.json') as f:
        params.update(json.load(f))

# Geometry parameters
L = params['L']  # [mm] Plate length in x-direction
H = params['H']  # [mm] Plate height in y-direction
R0 = params['R0']  # [mm] Central hole radius

# Material parameters
E = params['E']  # Young's modulus (same units as in the original script)
nu = params['nu']  # [-] Poisson's ratio

# ======================
# ABAQUS IMPORTS
# ======================
from abaqus import *
from abaqusConstants import *
from interaction import *

# ======================
# SIMULATION PARAMETERS
# ======================
disp_factor = 0.01  # Displacement factor (0.1*H)
mesh_frac = 0.05  # Mesh size fraction (1/20 of plate dimension)

# ======================
# MODEL SETUP
# ======================
model = mdb.models['Model-1']  # Main model container

# ======================
# PART CREATION
# ======================
# Create sketch for plate with hole
sketch = model.ConstrainedSketch(name='plate_profile', sheetSize=max(L,H)*2)

# Draw rectangular plate
sketch.rectangle(point1=(-L/2, H/2), point2=(L/2, -H/2))

# Add central hole
sketch.CircleByCenterPerimeter(center=(0.0, 0.0), point1=(R0, 0.0))

# Create 2D planar part from sketch
part = model.Part(
    dimensionality=TWO_D_PLANAR,  # 2D analysis
    name='Plate',  # Changed from 'Part-1' for clarity
    type=DEFORMABLE_BODY
)
part.BaseShell(sketch=model.sketches['plate_profile'])
del model.sketches['plate_profile']  # Clean up sketch

# ======================
# MATERIAL DEFINITION
# ======================
material = model.Material(name='Test_Material')  # Changed from 'Material-1'
material.Elastic(table=((E, nu), ))  # Linear elastic properties

# ======================
# SECTION ASSIGNMENT
# ======================
model.HomogeneousSolidSection(
    material='Test_Material',  # Using defined material
    name='Plate_Section',  # Changed from 'Section-1'
    thickness=None  # 2D plane stress/strain
)

# Create set for full plate (excluding hole)
part.Set(
    faces=part.faces.getSequenceFromMask(('[#1 ]', )),  # Original face selection
    name='Full_Plate'  # Changed from 'Set-1'
)

# Assign section to plate
part.SectionAssignment(
    offset=0.0, 
    offsetField='', 
    offsetType=MIDDLE_SURFACE, 
    region=part.sets['Full_Plate'],  # Applying to created set
    sectionName='Plate_Section',  # Using defined section
    thicknessAssignment=FROM_SECTION
)

# ======================
# ASSEMBLY
# ======================
assembly = model.rootAssembly
assembly.DatumCsysByDefault(CARTESIAN)  # Default coordinate system
assembly.Instance(dependent=ON, name='Plate_Instance', part=part)  # Changed from 'Part-1-1'

# ======================
# ANALYSIS STEP
# ======================
model.StaticStep(name='Tensile_Step', previous='Initial')  # Changed from 'Step-1'
model.steps['Tensile_Step'].setValues(initialInc=0.1, maxInc=0.1)  # Increment control
part_instance = assembly.instances['Plate_Instance']  # Get part instance

# ======================
# BOUNDARY CONDITIONS
# ======================
# Top edge coupling setup
upper_edges = part_instance.edges.findAt(((0.0, H/2, 0.0), ))  # Find top edge
rp_feature = assembly.ReferencePoint(point=(0.0, H/2, 0.0))  # Ref point at top center
rp = assembly.referencePoints[rp_feature.id]  # Get reference point object
rp_set = assembly.Set(name='Top_RP', referencePoints=(rp,))  # Changed from 'RP_Set'

# Create surface from upper edge for coupling
assembly.Surface(name='Top_Surface', side1Edges=upper_edges)  # Changed from 's_Surf-1'

# Create kinematic coupling between RP and edge
model.Coupling(
    controlPoint=rp_set,
    couplingType=KINEMATIC,
    influenceRadius=WHOLE_SURFACE,
    name='Top_Coupling',  # Changed from 'Coupling-1'
    surface=assembly.surfaces['Top_Surface'],
    u1=ON,  # Couple X-displacement
    u2=ON,  # Couple Y-displacement
    ur3=OFF  # Free rotation
)

# Fixed corner at bottom left
bottom_left_vertex = part_instance.vertices.findAt(((-L/2, -H/2, 0.0), ))
assembly.Set(name='Fixed_Corner', vertices=bottom_left_vertex)  # Changed from 'Bottom_Left_Vertex'
model.DisplacementBC(
    name='Fix_Corner',
    createStepName='Tensile_Step',
    distributionType=UNIFORM, 
    region=assembly.sets['Fixed_Corner'],
    u1=0.0,  # Fix X-displacement
    u2=0.0,  # Fix Y-displacement
    ur3=UNSET  # Free rotation
)

# Roller support at bottom edge
lower_edges = part_instance.edges.findAt(((0.0, -H/2, 0.0), ))
assembly.Set(edges=lower_edges, name='Bottom_Edge')  # Changed from 'Low_Edge_Set'
model.DisplacementBC(
    name='Roller_Bottom',  # Changed from 'Roller_Down'
    createStepName='Tensile_Step',
    region=assembly.sets['Bottom_Edge'],
    u1=UNSET,  # Free X-displacement
    u2=0.0,    # Fix Y-displacement
    ur3=UNSET  # Free rotation
)

# Applied displacement at top (via reference point)
model.DisplacementBC(
    name='Applied_Displacement',  # Changed from 'Roller_Up'
    createStepName='Tensile_Step',
    region=rp_set,  # Apply to reference point
    u1=UNSET,  # Free X-displacement
    u2=disp_factor * H,  # Applied displacement
    ur3=UNSET  # Free rotation
)

# Side edge roller supports
left_edges = part_instance.edges.findAt(((-L/2, 0.0, 0.0), ))
right_edges = part_instance.edges.findAt(((L/2, 0.0, 0.0), ))

assembly.Set(edges=left_edges, name='Left_Edge')
assembly.Set(edges=right_edges, name='Right_Edge')

model.DisplacementBC(
    name='Roller_Left',
    createStepName='Tensile_Step',
    region=assembly.sets['Left_Edge'],
    u1=0.0,   # Fix X-displacement
    u2=UNSET, # Free Y-displacement
    ur3=UNSET # Free rotation
)

model.DisplacementBC(
    name='Roller_Right',
    createStepName='Tensile_Step',
    region=assembly.sets['Right_Edge'],
    u1=0.0,   # Fix X-displacement
    u2=UNSET, # Free Y-displacement
    ur3=UNSET # Free rotation
)

# ======================
# MESHING
# ======================
# Create partitioning planes
yz_datum = part.DatumPlaneByPrincipalPlane(offset=0.0, principalPlane=YZPLANE)
xz_datum = part.DatumPlaneByPrincipalPlane(offset=0.0, principalPlane=XZPLANE)

# Partition faces for better meshing
part.PartitionFaceByDatumPlane(
    datumPlane=part.datums[yz_datum.id],
    faces=part.faces.getSequenceFromMask(('[#1 ]', ))
)
part.PartitionFaceByDatumPlane(
    datumPlane=part.datums[xz_datum.id],
    faces=part.faces.getSequenceFromMask(('[#3 ]', ))
)

# Generate mesh
mesh_size = min(L,H) * mesh_frac
part.seedPart(deviationFactor=0.1, minSizeFactor=0.1, size=mesh_size)
part.generateMesh()

# ======================
# JOB SUBMISSION
# ======================
job = mdb.Job(
    name='Tensile_Test',  # Changed from 'Job-1'
    model='Model-1', 
    type=ANALYSIS, 
    memory=90, 
    memoryUnits=PERCENTAGE, 
    numCpus=1
)
job.submit(consistencyChecking=OFF)