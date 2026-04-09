#!/bin/bash
# Package Node.js project for distribution
# Usage: ./package-project.sh <project-name> <version> [output-dir]

set -e

PROJECT_NAME="$1"
VERSION="$2"
OUTPUT_DIR="${3:-.}"

if [ -z "$PROJECT_NAME" ] || [ -z "$VERSION" ]; then
    echo "Usage: ./package-project.sh <project-name> <version> [output-dir]"
    exit 1
fi

# Remove 'v' prefix from version for filename
VERSION_CLEAN="${VERSION#v}"

# Output filename
OUTPUT_FILE="${OUTPUT_DIR}/${PROJECT_NAME}-${VERSION_CLEAN}.zip"

# Create temporary directory for packaging
TEMP_DIR=$(mktemp -d)
PACKAGE_DIR="${TEMP_DIR}/${PROJECT_NAME}-${VERSION_CLEAN}"

mkdir -p "$PACKAGE_DIR"

echo "Packaging ${PROJECT_NAME} version ${VERSION}..."

# Check for package.json
if [ -f "package.json" ]; then
    # Run build if build script exists
    if grep -q '"build"' package.json; then
        echo "Running build..."
        npm run build
    fi

    # Copy dist directory if it exists
    if [ -d "dist" ]; then
        echo "Copying dist/ directory..."
        cp -r dist "$PACKAGE_DIR/"
    fi

    # Copy package.json
    cp package.json "$PACKAGE_DIR/"

    # Copy README if exists
    if [ -f "README.md" ]; then
        cp README.md "$PACKAGE_DIR/"
    fi

    # Copy LICENSE if exists
    if [ -f "LICENSE" ]; then
        cp LICENSE "$PACKAGE_DIR/"
    fi

    # Check for bin field and copy bin files
    if [ -d "bin" ]; then
        echo "Copying bin/ directory..."
        cp -r bin "$PACKAGE_DIR/"
    fi

    # Copy node_modules for production if needed
    # Uncomment the following lines if you want to include dependencies
    # echo "Installing production dependencies..."
    # npm install --production --prefix "$PACKAGE_DIR"

else
    echo "Warning: No package.json found. Copying all files..."
    # Copy all files except .git and node_modules
    find . -type f ! -path "./.git/*" ! -path "./node_modules/*" ! -path "./${OUTPUT_FILE}" -exec cp --parents {} "$PACKAGE_DIR/" \;
fi

# Create zip file
echo "Creating zip file: ${OUTPUT_FILE}"
cd "$TEMP_DIR"
zip -r "$OUTPUT_FILE" "${PROJECT_NAME}-${VERSION_CLEAN}"
cd - > /dev/null

# Cleanup
rm -rf "$TEMP_DIR"

echo "Package created: ${OUTPUT_FILE}"
echo "$OUTPUT_FILE"
