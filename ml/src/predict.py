import torch
import torch.nn as nn
from torchvision import transforms
from torchvision.models import efficientnet_b1
from PIL import Image
from pathlib import Path


# -----------------------------
# 1. Configuration
# -----------------------------

# Get project root directory
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Path to trained model
MODEL_PATH = (
    PROJECT_ROOT
    / "models"
    / "sugarcane_efficientnet_b1_final.pth"
)

# Folder containing external images
IMAGE_DIR = PROJECT_ROOT / "external_images"

# Image size used during training
IMAGE_SIZE = 240

# Use GPU if available, otherwise CPU
device = torch.device(
    "cuda" if torch.cuda.is_available() else "cpu"
)


# -----------------------------
# 2. Load checkpoint
# -----------------------------

checkpoint = torch.load(
    MODEL_PATH,
    map_location=device
)

classes = checkpoint["classes"]

print("Classes:", classes)
print("Device:", device)


# -----------------------------
# 3. Create model
# -----------------------------

model = efficientnet_b1(weights=None)

# Get classifier input size
in_features = model.classifier[1].in_features

# Replace classifier for our 11 classes
model.classifier[1] = nn.Linear(
    in_features,
    checkpoint["num_classes"]
)

# Load trained weights
model.load_state_dict(
    checkpoint["model_state_dict"]
)

# Move model to device
model = model.to(device)

# Evaluation mode
model.eval()


# -----------------------------
# 4. Image preprocessing
# -----------------------------

transform = transforms.Compose([
    transforms.Resize((IMAGE_SIZE, IMAGE_SIZE)),

    transforms.ToTensor(),

    transforms.Normalize(
        mean=checkpoint["mean"],
        std=checkpoint["std"]
    )
])


# -----------------------------
# 5. Find all images
# -----------------------------

# Supported image formats
valid_extensions = {
    ".jpg",
    ".jpeg",
    ".png"
}

# Find each image only once
image_paths = sorted(
    [
        path
        for path in IMAGE_DIR.iterdir()
        if path.is_file()
        and path.suffix.lower() in valid_extensions
    ]
)

print()
print(f"Found {len(image_paths)} images.")


# -----------------------------
# 6. Check if folder is empty
# -----------------------------

if len(image_paths) == 0:

    print()
    print("No images found in external_images folder.")
    print("Please add JPG, JPEG, or PNG images.")

    exit()


# -----------------------------
# 7. Predict all images
# -----------------------------

for image_path in image_paths:

    # Load image
    image = Image.open(image_path).convert("RGB")

    # Apply preprocessing
    input_tensor = transform(image)

    # Add batch dimension
    input_tensor = input_tensor.unsqueeze(0)

    # Move image to device
    input_tensor = input_tensor.to(device)


    # -----------------------------
    # 8. Make prediction
    # -----------------------------

    with torch.no_grad():

        outputs = model(input_tensor)

        probabilities = torch.softmax(
            outputs,
            dim=1
        )

        confidence, predicted_class = torch.max(
            probabilities,
            dim=1
        )


    # -----------------------------
    # 9. Get prediction result
    # -----------------------------

    predicted_index = predicted_class.item()

    predicted_name = classes[predicted_index]

    confidence_percentage = (
        confidence.item() * 100
    )


    # -----------------------------
    # 10. Display result
    # -----------------------------

    print()
    print("=" * 55)

    print(
        f"Image      : {image_path.name}"
    )

    print(
        f"Prediction : {predicted_name}"
    )

    print(
        f"Confidence : {confidence_percentage:.2f}%"
    )

    print("=" * 55)