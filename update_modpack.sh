#!/bin/bash
# update_modpack.sh
# Zips a local folder on Windows (via Python), tracks with Git LFS, and pushes to GitHub
# Script can live outside the Git repo; Git operations target the repo folder

# --- PATHS ---
# GitHub repository folder
REPO_ROOT="/c/Users/iwanw/Documents/GitHub/REPOCymraeg"

# Local source folder to zip
SOURCE_DIR="$APPDATA/r2modmanPlus-local/REPO/profiles/REPOCymraeg"

# Where to save the zip (inside the repo)
OUTPUT_DIR="$REPO_ROOT/Mod"
ZIP_NAME="ModPack.zip"

# --- ENSURE OUTPUT DIRECTORY EXISTS ---
mkdir -p "$OUTPUT_DIR"

# Convert OUTPUT_DIR to Windows path for Python
WIN_OUTPUT_DIR=$(cygpath -w "$OUTPUT_DIR")
ZIP_PATH="$WIN_OUTPUT_DIR\\$ZIP_NAME"

# --- CHECK SOURCE DIRECTORY ---
if [ ! -d "$SOURCE_DIR" ]; then
    echo "ERROR: Source folder not found: $SOURCE_DIR"
    exit 1
fi

echo "Creating zip using Python..."

# --- ZIP USING PYTHON ---
python - <<END
import zipfile, os

source_dir = r"$SOURCE_DIR"
output_path = r"$ZIP_PATH"

# Ensure the parent folder exists
if not os.path.exists(os.path.dirname(output_path)):
    os.makedirs(os.path.dirname(output_path))

# Remove existing zip
if os.path.exists(output_path):
    os.remove(output_path)

with zipfile.ZipFile(output_path, "w", zipfile.ZIP_DEFLATED) as zf:
    for root, dirs, files in os.walk(source_dir):
        # Exclude .doorstop_version folder
        if ".doorstop_version" in dirs:
            dirs.remove(".doorstop_version")
        for f in files:
            file_path = os.path.join(root, f)
            arcname = os.path.relpath(file_path, start=source_dir)
            zf.write(file_path, arcname)
END

echo "Zip created at $ZIP_PATH"

# --- GIT LFS ---
git -C "$REPO_ROOT" lfs track "$ZIP_PATH"
git -C "$REPO_ROOT" add .gitattributes

# --- COMMIT & PUSH ---
git -C "$REPO_ROOT" add "$ZIP_PATH"
git -C "$REPO_ROOT" commit -m "Update ModPack.zip (excluded doorstop files)"
git -C "$REPO_ROOT" push

echo "Done."
