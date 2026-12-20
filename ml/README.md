# Sugarcane leaf classification · ML pipeline

[Project](../README.md) · [Inference API](../backend/README.md) · [Dataset notes](dataset_info.md)

This folder contains the eleven-class EfficientNet-B1 research pipeline imported from [RiteshGite/sugar-disesaseDetection-ml at 0b7baba](https://github.com/RiteshGite/sugar-disesaseDetection-ml/tree/0b7baba156f7861793a8392cdc3bf11588758fb6). It is a source snapshot. The original repository remains separate.

## Models in the installed app

- **Image Help** runs an ONNX export of the six-class backend model. Its [label file](../frontend/android/app/src/release/assets/leaf-labels.txt) lists Deficiencies, Healthy, Mawa, Pest infestation, Rust and Smut in output order. Below 65% confidence the app shows a warning. See [how to scan a leaf](../farmer.md#5-scan-a-leaf) and [how to export the classifier](../deploy/README.md#updating-the-classifier).
- **Ask AI** downloads a separate Qwen3-0.6B language model. It uses [field summaries](../frontend/lib/services/farm_chat.dart) and recent conversation. Leaf photographs and classifier predictions are outside its input. Changing starter questions requires no model training.
- **Insights** calculates a field average from satellite images through Earth Engine. The [farmer guide](../farmer.md#8-read-satellite-results) explains why the observation date matters.

## Setup and data

Run from `ml/`. Use a separate environment so experiments do not change the API dependencies.

```bash
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
mkdir -p data/raw models
```

Supply your own labeled images in `data/raw/<class name>/`. The original repository does not include the training dataset or trained eleven-class weights. The [external images](external_images/) are individual examples for inference. Keep them separate from training and validation data.

Expected categories include Healthy Leaves, Dried Leaves, Yellow Leaf, Viral Disease, Smut, Sett Rot, Pokkah Boeng, Grassy Shoot, Brown Rust, Brown Spot and Banded Chlorosis. Folder names determine the class indices. Check the mapping printed by the notebook.

## Experiment workflow

1. Run `python src/check_dataset.py` to count JPEG and PNG files in each class.
2. Start `jupyter notebook` and open [01_eda.ipynb](notebooks/01_eda.ipynb). Inspect class imbalance, dimensions, damaged files, duplicates and label conflicts.
3. From `ml/` run `python src/clean_dataset.py`. It copies images into `data/cleaned/`, excludes cross-class byte duplicates and removes repeated copies within the cleaned set.
4. Run `python src/split_dataset.py`. The stratified split uses seed 42 and writes 70% train, 15% validation and 15% test under `data/split/`. Begin with empty output folders to avoid mixing datasets across runs.
5. Run [02_training_setup.ipynb](notebooks/02_training_setup.ipynb) with the kernel working directory set to `ml/notebooks/`. Paths use `../data/` and `../models/`. The notebook prepares 240 × 240 images, loads pretrained EfficientNet-B1 weights, applies class-weighted loss and uses AdamW. It includes a smoke-training epoch, a training loop, held-out evaluation, a classification report and a confusion matrix.
6. Run the final export cell, then `python src/predict.py` from `ml/`. It reads the exported checkpoint and prints a predicted class and confidence for each external image.

## Model compatibility

| Property | [App inference](../backend/services/ai_model_loader.py) | [Research inference](src/predict.py) |
| --- | --- | --- |
| Checkpoint directory | `backend/saved_models/` | `ml/models/` |
| Output labels | 6, defined in backend settings | 11, saved with the checkpoint |
| Image size | 224 × 224 | 240 × 240 |
| Classifier | Hidden layer with 256 units and SiLU | Single replacement linear layer |
| File format | PyTorch state dictionary | Dictionary with weights, class names, class count, mean and standard deviation |

Both files are named `sugarcane_efficientnet_b1_final.pth`. Keep the app checkpoint in place. To integrate an experimental model, update the API loader, transform and label order together, map each label to localized app guidance and validate the complete scan flow before deployment. The app’s existing confidence threshold needs separate evaluation for any new model.
