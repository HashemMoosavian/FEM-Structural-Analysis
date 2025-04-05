# %%
import os
from abaqus import *
from abaqusConstants import *
from interaction import * 

#%% 
# Create Model
model = mdb.models['Model-1']

# Sketch and Part Creation
sketch = model.ConstrainedSketch(name='__profile__', sheetSize=200.0)
sketch.rectangle(point1=(-40.0, 20.0), point2=(40.0, -20.0))
part = model.Part(name='Part-1', dimensionality=THREE_D, type=DEFORMABLE_BODY)
part.BaseSolidExtrude(depth=3.0, sketch=sketch)
del model.sketches['__profile__']

# Material and Section Assignment
material = model.Material(name='Material-1')
material.Elastic(table=((2e9, 0.25), ))
section = model.HomogeneousSolidSection(name='Section-1', material='Material-1')

# Assign Section to Part
cells = part.cells.getSequenceFromMask(('[#1 ]',), )
part.Set(cells=cells, name='Set-1')
part.SectionAssignment(region=part.sets['Set-1'], sectionName='Section-1')

# Assembly
assembly = model.rootAssembly
assembly.DatumCsysByDefault(CARTESIAN)
instance = assembly.Instance(name='Part-1-1', part=part, dependent=ON)

# Reference Point and Coupling Constraint
ref_point = assembly.ReferencePoint(point=instance.InterestingPoint(instance.edges[11], MIDDLE))
assembly.Set(name='m_Set-1', referencePoints=(assembly.referencePoints[ref_point.id],))
assembly.Surface(name='s_Surf-1', side1Faces=instance.faces.getSequenceFromMask(('[#8 ]',), ))
model.Coupling(name='Constraint-1', controlPoint=assembly.sets['m_Set-1'], surface=assembly.surfaces['s_Surf-1'], couplingType=KINEMATIC, influenceRadius=WHOLE_SURFACE, u1=ON, u2=ON, u3=ON, ur1=ON, ur2=ON, ur3=ON)

# Boundary Conditions
model.StaticStep(name='Step-1', previous='Initial')
model.steps['Step-1'].setValues(initialInc=0.1, maxInc=0.1)

assembly.Set(name='Set-3', faces=instance.faces.getSequenceFromMask(('[#2 ]',), ))
model.DisplacementBC(name='BC-1', createStepName='Step-1', region=assembly.sets['Set-3'], u1=0.0, u2=0.0, u3=0.0)

assembly.Set(name='Set-4', referencePoints=(assembly.referencePoints[ref_point.id],))
model.DisplacementBC(name='BC-2', createStepName='Step-1', region=assembly.sets['Set-4'], u1=0.0, u2=0.5, u3=0.0, ur1=0.0, ur2=0.0, ur3=0.0)



# Meshing
part.seedPart(size=4.0, deviationFactor=0.1, minSizeFactor=0.1)
part.generateMesh()
assembly.regenerate()

# Job Submission
job = mdb.Job(name='Job-1', model='Model-1', type=ANALYSIS, memory=90, memoryUnits=PERCENTAGE, numCpus=1, numGPUs=0, numThreadsPerMpiProcess=1)
job.submit(consistencyChecking=OFF)


