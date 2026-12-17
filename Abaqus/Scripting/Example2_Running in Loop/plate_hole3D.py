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
params = {'L': 50.0, 'H': 25.0, 'R0': 2.0, 'E': 2e9, 'nu': 0.25, 'd': 1.0}

# Values in config.json (written by run_batch.py / run_sweep.py) override the defaults
if os.path.exists('config.json'):
    with open('config.json') as f:
        params.update(json.load(f))

# Geometry parameters
L = params['L']  # [mm] Plate length in x-direction
H = params['H']  # [mm] Plate height in y-direction
R0 = params['R0']  # [mm] Central hole radius
d0 = params['d']  # [mm] Plate thickness (z-direction)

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
disp = 0.01 * H  # Displacement factor 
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

# Create 3D planar part from sketch
part = model.Part(
    dimensionality=THREE_D,  # 3D analysis
    name='Plate',  
    type=DEFORMABLE_BODY
)
part.BaseSolidExtrude(depth=d0, sketch=sketch)
del model.sketches['plate_profile']  # Clean up sketch

# ======================
# MATERIAL DEFINITION
# ======================
material = model.Material(name='Test_Material')  
material.Elastic(table=((E, nu), ))  # Linear elastic properties

# ======================
# SECTION ASSIGNMENT
# ======================
model.HomogeneousSolidSection(
    material='Test_Material',  
    name='Plate_Section',  
)

# Create set for full plate (excluding hole)
part.Set(
    cells=part.cells.getSequenceFromMask(('[#1 ]', )),  # Original face selection
    name='Full_Plate'  # Changed from 'Set-1'
)

# Assign section to plate
part.SectionAssignment(
    region=part.sets['Full_Plate'],  # Applying to created set
    sectionName='Plate_Section',  # Using defined section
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
# Top surface coupling setup
# top_surface = part.faces.getByBoundingBox(-L/2, H/2-1e-6, -1, L/2, H/2+1e-6, d+1)  # Small tolerance
# part.Surface(name='Top_Surface', side1Faces=top_surface)
top_faces = part.faces.getByBoundingBox(
    xMin=-L/2, yMin=H/2-1e-6, zMin=0,
    xMax=L/2, yMax=H/2+1e-6, zMax=d0
)  # Tighter Z-range (0 to d)

# 2. Create surface on ASSEMBLY (not part)
assembly.Surface(
    name='Top_Surface',
    side1Faces=part_instance.faces.getByBoundingBox(
        xMin=-L/2, yMin=H/2-1e-6, zMin=0,
        xMax=L/2, yMax=H/2+1e-6, zMax=d0
    )
)


# top_surface  = part_instance.faces.findAt(((0.0, H/2, d/2), ))  # Find top surface
rp_feature = assembly.ReferencePoint(point=(0.0, H/2, d0/2))  # Ref point at top center
rp = assembly.referencePoints[rp_feature.id]  # Get reference point object
rp_set = assembly.Set(name='Top_RP', referencePoints=(rp,))  

# Create surface from upper edge for coupling
# assembly.Surface(name='Top_Surface', side1Faces=top_surface)  

# Create kinematic coupling between RP and edge
model.Coupling(
    controlPoint=rp_set,
    couplingType=KINEMATIC,
    influenceRadius=WHOLE_SURFACE,
    name='Top_Coupling',  # Changed from 'Coupling-1'
    surface=assembly.surfaces['Top_Surface'],
    u1=ON, 
    u2=ON, 
    u3=ON, 
    ur1=OFF, 
    ur2=OFF, 
    ur3=OFF
)

# ======================
# 3D BOUNDARY CONDITIONS (Corrected)
# ======================

# 1. Fixed corner at bottom left (3D version)
bottom_left_vertex = part_instance.vertices.findAt(((-L/2, -H/2, 0.0), ))
assembly.Set(name='Fixed_Corner', vertices=bottom_left_vertex)


# 2. Roller support at bottom edge (3D version)
bottom_faces = part_instance.faces.getByBoundingBox(
    xMin=-L/2, yMin=-H/2-1e-6, zMin=0,
    xMax=L/2, yMax=-H/2+1e-6, zMax=d0
)

bottom_region = assembly.Set(
    name='Bottom_Region',
    faces=bottom_faces
)
model.DisplacementBC(
    name='Roller_Bottom',
    createStepName='Tensile_Step',
    region=bottom_region,
    u1=UNSET,  # Free X
    u2=0.0,    # Fix Y
    u3=UNSET,    # NEW: Fix Z for 3D
    ur1=UNSET,
    ur2=UNSET,
    ur3=UNSET
)


# 3. Applied displacement at top (via reference point)
model.DisplacementBC(
    name='Applied_Displacement',
    createStepName='Tensile_Step',
    region=rp_set,
    u1=UNSET,  # Changed: Fix X to prevent rigid body motion
    u2=disp,  # Applied Y displacement
    u3=UNSET,  # NEW: Fix Z
    ur1=0,
    ur2=0,
    ur3=0
)

# 4. Side face roller supports (3D version)
left_faces = part_instance.faces.getByBoundingBox(
    xMin=-L/2-1e-6, yMin=-H/2, zMin=0,
    xMax=-L/2+1e-6, yMax=H/2, zMax=d0
)
right_faces = part_instance.faces.getByBoundingBox(
    xMin=L/2-1e-6, yMin=-H/2, zMin=0,
    xMax=L/2+1e-6, yMax=H/2, zMax=d0
)


left_region = assembly.Set(
    name='Left_Region',
    faces=left_faces
)
right_region = assembly.Set(
    name='Right_Region',
    faces=right_faces
)
model.DisplacementBC(
    name='Roller_Left',
    createStepName='Tensile_Step',
    region=left_region,
    u1= 0.0,  # Free X
    u2=UNSET,    # Fix Y
    u3=UNSET,    # NEW: Fix Z for 3D
    ur1=UNSET,
    ur2=UNSET,
    ur3=UNSET
)

model.DisplacementBC(
    name='Roller_Right',
    createStepName='Tensile_Step',
    region=right_region,
    u1= 0.0,  # Free X
    u2=UNSET,    # Fix Y
    u3=UNSET,    # NEW: Fix Z for 3D
    ur1=UNSET,
    ur2=UNSET,
    ur3=UNSET
)



# ======================
# MESHING
# ======================
# Create partitioning planes
yz_datum = part.DatumPlaneByPrincipalPlane(offset=0.0, principalPlane=YZPLANE)

part.PartitionCellByDatumPlane(
    datumPlane=part.datums[yz_datum.id],
    cells=part.cells.getSequenceFromMask(('[#1 ]', ))
)



xz_datum = part.DatumPlaneByPrincipalPlane(offset=0.0, principalPlane=XZPLANE)

part.PartitionCellByDatumPlane(
    datumPlane=part.datums[xz_datum.id],
    cells=part.cells.getSequenceFromMask(('[#3 ]', ))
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