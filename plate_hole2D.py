# -*- coding: mbcs -*-


import os
from abaqus import *
from abaqusConstants import *
from interaction import * 
import json

with open('config.json') as f:
    params = json.load(f)

L = params['L'] # Length of rectangle (x-direction)
H = params['H'] # Height of rectangle (y-direction)
R0 = params['R0'] # Radius of circle
E = params['E'] # Elastic modulus (Pa)
nu = params['nu']  # Poisson's ratio

disp_factor = 0.01 # Displacement factor (0.1*H)
mesh_frac = 0.05  # Mesh size fraction (1/100 of plate dimension)

# Create model
model = mdb.models['Model-1']

# Sketch and Part Creation
sketch = model.ConstrainedSketch(name='__profile__', sheetSize=max(L,H)*2)
sketch.rectangle(point1=(-L/2, H/2), point2=(L/2, -H/2))
sketch.CircleByCenterPerimeter(center=(0.0, 0.0), point1=(R0, 0.0))

part = model.Part(
    dimensionality=TWO_D_PLANAR, 
    name='Part-1', 
    type=DEFORMABLE_BODY
)
part.BaseShell(sketch=sketch)
del model.sketches['__profile__']

# Material Properties
material = model.Material(name='Material-1')
material.Elastic(table=((E, nu), ))

# Section Assignment
model.HomogeneousSolidSection(
    material='Material-1', 
    name='Section-1', 
    thickness=None
)
part.Set(
    faces=part.faces.getSequenceFromMask(('[#1 ]', )), 
    name='Set-1'
)
part.SectionAssignment(
    offset=0.0, 
    offsetField='', 
    offsetType=MIDDLE_SURFACE, 
    region=part.sets['Set-1'], 
    sectionName='Section-1', 
    thicknessAssignment=FROM_SECTION
)

# Assembly
assembly = model.rootAssembly
assembly.DatumCsysByDefault(CARTESIAN)
assembly.Instance(dependent=ON, name='Part-1-1', part=part)




# Analysis Setup
model.StaticStep(name='Step-1', previous='Initial')
model.steps['Step-1'].setValues(initialInc=0.1, maxInc=0.1)
part_instance = assembly.instances['Part-1-1']

assembly.ReferencePoint(point=(0.0, H/2, 0.0))
assembly.Set(name='m_Set-1', referencePoints=(
    assembly.referencePoints[4], ))
assembly.Surface(name='s_Surf-1', side1Edges=
    assembly.instances['Part-1-1'].edges.getSequenceFromMask(
    ('[#2 ]', ), ))
model.Coupling(controlPoint=
    assembly.sets['m_Set-1'], couplingType=KINEMATIC, 
    influenceRadius=WHOLE_SURFACE, localCsys=None, name='Constraint-1', 
    surface=assembly.surfaces['s_Surf-1'], u1=ON, u2=
    ON, ur3=OFF)
assembly.Set(name='Set-2', vertices=
    assembly.instances['Part-1-1'].vertices.getSequenceFromMask(
    ('[#8 ]', ), ))
model.DisplacementBC(amplitude=UNSET, createStepName='Step-1', 
    distributionType=UNIFORM, fieldName='', fixed=OFF, localCsys=None, name=
    'BC-1', region=assembly.sets['Set-2'], u1=0.0, 
    u2=0.0, ur3=UNSET)
assembly.Set(edges=
    assembly.instances['Part-1-1'].edges.getSequenceFromMask(
    ('[#8 ]', ), ), name='Set-3')
model.DisplacementBC(amplitude=UNSET, createStepName='Step-1', 
    distributionType=UNIFORM, fieldName='', fixed=OFF, localCsys=None, name=
    'BC-2', region=assembly.sets['Set-3'], u1=UNSET, 
    u2=0.0, ur3=UNSET)
assembly.Set(name='Set-4', referencePoints=(
    assembly.referencePoints[4], ))
model.DisplacementBC(amplitude=UNSET, createStepName='Step-1', 
    distributionType=UNIFORM, fieldName='', fixed=OFF, localCsys=None, name=
    'BC-3', region=assembly.sets['Set-4'], u1=UNSET, 
    u2= disp_factor * H, ur3=UNSET)

# Meshing with size as 1/100 of plate dimension
# Partitioning
yz_datum = part.DatumPlaneByPrincipalPlane(
    offset=0.0, 
    principalPlane=YZPLANE
)
xz_datum = part.DatumPlaneByPrincipalPlane(
    offset=0.0, 
    principalPlane=XZPLANE
)
part.PartitionFaceByDatumPlane(
    datumPlane=part.datums[yz_datum.id],
    faces=part.faces.getSequenceFromMask(('[#1 ]', ))
)
part.PartitionFaceByDatumPlane(
    datumPlane=part.datums[xz_datum.id],
    faces=part.faces.getSequenceFromMask(('[#3 ]', ))
)
mesh_size = min(L,H) * mesh_frac
part.seedPart(
    deviationFactor=0.1, 
    minSizeFactor=0.1, 
    size=mesh_size
)
part.generateMesh()

# Job Submission
job = mdb.Job(
    name='Job-1', 
    model='Model-1', 
    type=ANALYSIS, 
    memory=90, 
    memoryUnits=PERCENTAGE, 
    numCpus=1, 
    numGPUs=0, 
    numThreadsPerMpiProcess=1
)
job.submit(consistencyChecking=OFF)