"""Export the six-class app checkpoint and compare it to PyTorch on all example photos."""
import sys
from pathlib import Path

import numpy as np
import torch
import onnx
import onnxruntime as ort

root = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(root / "backend"))
from core.config import settings
from services.ai_model_loader import load_disease_model
from utils.image_utils import preprocess_image

settings.DEVICE = torch.device("cpu")
settings.MODEL_PATH = root / 'backend/saved_models/sugarcane_efficientnet_b1_final.pth'
assets = root / "frontend/android/app/src/release/assets"
assets.mkdir(exist_ok=True, parents=True)
path = assets / "leaf.onnx"
torch.set_num_threads(2)
model = torch.nn.Sequential(load_disease_model(), torch.nn.Softmax(dim=1)).eval()
torch.onnx.export(model, torch.zeros(1, 3, 224, 224), str(path),
                  input_names=['image'], output_names=['probabilities'],
                  opset_version=17, dynamo=False)
onnx.checker.check_model(str(path))
session = ort.InferenceSession(str(path), providers=['CPUExecutionProvider'])
samples = list((root / 'ml/external_images').glob('*.png'))
assert samples
with torch.no_grad():
    for sample in samples:
        tensor = preprocess_image(sample.read_bytes())
        expected = model(tensor).numpy()
        actual = session.run(None, {'image':tensor.numpy()})[0]
        np.testing.assert_allclose(expected, actual, atol=1e-5, rtol=1e-4)
        assert expected.argmax() == actual.argmax()
(assets / 'leaf-labels.txt').write_text('\n'.join(settings.CLASS_NAMES) + '\n')
print(f'Passed {len(samples)} numerical comparisons')
