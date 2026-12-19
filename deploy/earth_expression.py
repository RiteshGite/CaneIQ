"""Generate the Android REST template offline using the Earth Engine Python SDK."""
import json
from pathlib import Path
import ee
from ee.apitestcase import ApiTestCase

ApiTestCase().InitializeApi()
# Replace these constants before submitting the expression.
region = ee.Geometry.Polygon(ee.List([[[73,19],[74,19],[74,20],[73,19]]]))
images = (ee.ImageCollection('COPERNICUS/S2_SR_HARMONIZED')
          .filterBounds(region).filterDate('START_DATE', 'END_DATE')
          .filter(ee.Filter.lt('CLOUDY_PIXEL_PERCENTAGE', 20))
          .sort('system:time_start', False))
image = ee.Image(images.first())
classes = image.select('SCL')
valid = classes.eq(4).Or(classes.eq(5)).Or(classes.eq(6))
ndvi = image.normalizedDifference(['B8', 'B4']).updateMask(valid)
mean = ndvi.reduceRegion(ee.Reducer.mean(), region, 10, maxPixels=1000000).get('nd')
result = ee.Algorithms.If(images.size(), ee.Dictionary({
    'mean_ndvi': mean, 'date': image.date().format('yyyy-MM-dd')
}), ee.Dictionary({'empty': True}))
expression = ee.serializer.encode(result, for_cloud_api=True)
for node in expression["values"].values():
    call = node.get("functionInvocationValue", {})
    if call.get("functionName") == "GeometryConstructors.Polygon":
        call["arguments"]["coordinates"] = {"constantValue": "FIELD_RING"}
expression["values"] = {k:v for k,v in expression["values"].items() if v != {"constantValue":[73,19]}}
path = Path(__file__).resolve().parents[1] / 'frontend/assets/earth_engine.json'
path.write_text(json.dumps(expression, indent=2) + '\n')
