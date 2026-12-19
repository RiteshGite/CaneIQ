from pathlib import Path
import shutil
import hashlib


# Original dataset
RAW_DIR = Path("data/raw")

# Cleaned dataset
CLEAN_DIR = Path("data/cleaned")


# Create cleaned dataset folder
CLEAN_DIR.mkdir(parents=True, exist_ok=True)


# Calculate MD5 hash of an image
def get_file_hash(file_path):

    hash_md5 = hashlib.md5()

    with open(file_path, "rb") as f:

        for chunk in iter(lambda: f.read(4096), b""):
            hash_md5.update(chunk)

    return hash_md5.hexdigest()


# Store image hash information
hash_map = {}


# Scan every image in the original dataset
for class_dir in sorted(RAW_DIR.iterdir()):

    if not class_dir.is_dir():
        continue

    for image_path in class_dir.iterdir():

        if image_path.suffix.lower() not in {".jpg", ".jpeg", ".png"}:
            continue

        file_hash = get_file_hash(image_path)

        hash_map.setdefault(file_hash, []).append(
            (class_dir.name, image_path)
        )


print("Total unique image groups:", len(hash_map))



# Store images that have conflicting class labels
conflicting_images = set()


# Find duplicate images appearing in different classes
for file_hash, entries in hash_map.items():

    classes_found = {
        class_name
        for class_name, _ in entries
    }

    # Same image exists under multiple labels
    if len(classes_found) > 1:

        for class_name, image_path in entries:

            conflicting_images.add(image_path)


print(
    "Images involved in cross-class conflicts:",
    len(conflicting_images)
)


# Copy images into the cleaned dataset
# while removing ambiguous cross-class duplicates

copied_images = 0
skipped_images = 0


for class_dir in sorted(RAW_DIR.iterdir()):

    if not class_dir.is_dir():
        continue

    class_name = class_dir.name

    # Create class folder
    output_class_dir = CLEAN_DIR / class_name
    output_class_dir.mkdir(parents=True, exist_ok=True)


    for image_path in class_dir.iterdir():

        if image_path.suffix.lower() not in {".jpg", ".jpeg", ".png"}:
            continue


        # Skip images involved in label conflicts
        if image_path in conflicting_images:

            skipped_images += 1
            continue


        # Copy valid image
        destination = output_class_dir / image_path.name

        shutil.copy2(
            image_path,
            destination
        )

        copied_images += 1


print("Copied images:", copied_images)
print("Skipped conflicting images:", skipped_images)

# Remove redundant same-class duplicates
# from the cleaned dataset

seen_hashes = set()

removed_duplicates = 0


for class_dir in sorted(CLEAN_DIR.iterdir()):

    if not class_dir.is_dir():
        continue


    for image_path in list(class_dir.iterdir()):

        if image_path.suffix.lower() not in {".jpg", ".jpeg", ".png"}:
            continue


        file_hash = get_file_hash(image_path)


        # Duplicate image already kept
        if file_hash in seen_hashes:

            image_path.unlink()

            removed_duplicates += 1

        else:

            seen_hashes.add(file_hash)


print(
    "Same-class duplicate files removed:",
    removed_duplicates
)


# Count images in the cleaned dataset

total_clean_images = 0


for class_dir in sorted(CLEAN_DIR.iterdir()):

    if not class_dir.is_dir():
        continue

    count = sum(
        1
        for image_path in class_dir.iterdir()
        if image_path.suffix.lower() in {".jpg", ".jpeg", ".png"}
    )

    print(f"{class_dir.name:25} : {count}")

    total_clean_images += count


print("\nTotal cleaned images:", total_clean_images)