#!/bin/bash
# Bump version number
# Usage: ./bump-version.sh <current-version> <bump-type>
# bump-type: patch, minor, major
# Example: ./bump-version.sh v1.0.0 minor -> v1.1.0

set -e

CURRENT_VERSION="$1"
BUMP_TYPE="$2"

# Remove 'v' prefix if present
VERSION="${CURRENT_VERSION#v}"

# Split version into components
MAJOR=$(echo "$VERSION" | cut -d. -f1)
MINOR=$(echo "$VERSION" | cut -d. -f2)
PATCH=$(echo "$VERSION" | cut -d. -f3)

# Default to 0 if empty
MAJOR=${MAJOR:-0}
MINOR=${MINOR:-0}
PATCH=${PATCH:-0}

# Bump version based on type
case "$BUMP_TYPE" in
    patch)
        PATCH=$((PATCH + 1))
        ;;
    minor)
        MINOR=$((MINOR + 1))
        PATCH=0
        ;;
    major)
        MAJOR=$((MAJOR + 1))
        MINOR=0
        PATCH=0
        ;;
    *)
        echo "Error: Unknown bump type '$BUMP_TYPE'. Use: patch, minor, or major" >&2
        exit 1
        ;;
esac

# Output new version with 'v' prefix
echo "v${MAJOR}.${MINOR}.${PATCH}"
