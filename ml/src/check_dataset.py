from pathlib import Path

DATASET_DIR = Path("data/raw")

IMAGE_EXTENSIONS = {
    ".jpg",
    ".jpeg",
    ".png"
}

total = 0

print("\nSugarcane Dataset")
print("=" * 50)

for class_dir in sorted(DATASET_DIR.iterdir()):

    if not class_dir.is_dir():
        continue

    images = [
        file
        for file in class_dir.iterdir()
        if file.suffix.lower() in IMAGE_EXTENSIONS
    ]

    count = len(images)

    total += count

    print(f"{class_dir.name:25} : {count}")

print("=" * 50)
print(f"Total images              : {total}")