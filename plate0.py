import os
from abaqus import *
from abaqusConstants import *

# Create Model
model = mdb.models['Model-1']

# Sketch and Part Creation
sketch = model.ConstrainedSketch(name='__profile__', sheetSize=200.0)
sketch.rectangle(point1=(-40.0, 20.0), point2=(40.0, -20.0))
part = model.Part(name='Part-1', dimensionality=THREE_D, type=DEFORMABLE_BODY)
part.BaseSolidExtrude(depth=3.0, sketch=sketch)
del model.sketches['__profile__']
