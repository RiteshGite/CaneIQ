from pathlib import Path
import shutil

from sklearn.model_selection import train_test_split


# Clean dataset location
CLEAN_DIR = Path("data/cleaned")

# Final train/validation/test dataset
SPLIT_DIR = Path("data/split")


# Split percentages
TRAIN_SIZE = 0.70
VAL_SIZE = 0.15
TEST_SIZE = 0.15


# Create split folders
for split_name in ["train", "val", "test"]:

    (SPLIT_DIR / split_name).mkdir(
        parents=True,
        exist_ok=True
    )


# Store all images and their labels
image_paths = []
labels = []


# Read images class by class
for class_dir in sorted(CLEAN_DIR.iterdir()):

    if not class_dir.is_dir():
        continue

    class_name = class_dir.name

    for image_path in class_dir.iterdir():

        if image_path.suffix.lower() not in {
            ".jpg",
            ".jpeg",
            ".png"
        }:
            continue

        image_paths.append(image_path)
        labels.append(class_name)


print("Total images:", len(image_paths))
print("Total classes:", len(set(labels)))


# First split:
# 70% train + 30% temporary
train_paths, temp_paths, train_labels, temp_labels = train_test_split(
    image_paths,
    labels,
    test_size=0.30,
    stratify=labels,
    random_state=42
)


# Second split:
# Divide the remaining 30% equally into
# validation and test
val_paths, test_paths, val_labels, test_labels = train_test_split(
    temp_paths,
    temp_labels,
    test_size=0.50,
    stratify=temp_labels,
    random_state=42
)


# Store all splits
splits = {
    "train": (train_paths, train_labels),
    "val": (val_paths, val_labels),
    "test": (test_paths, test_labels)
}


# Copy images into their respective folders
for split_name, (paths, split_labels) in splits.items():

    print(f"\nCreating {split_name} dataset...")

    for image_path, class_name in zip(
        paths,
        split_labels
    ):

        # Create class folder
        destination_dir = (
            SPLIT_DIR
            / split_name
            / class_name
        )

        destination_dir.mkdir(
            parents=True,
            exist_ok=True
        )


        # Copy image
        shutil.copy2(
            image_path,
            destination_dir / image_path.name
        )


    print(
        f"{split_name}: {len(paths)} images"
    )


# Final summary
print("\n==============================")
print("DATASET SPLIT COMPLETE")
print("==============================")

print("Train:", len(train_paths))
print("Validation:", len(val_paths))
print("Test:", len(test_paths))
print("Total:", len(image_paths))