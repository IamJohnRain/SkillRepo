#!/bin/bash
# Create GitHub release with assets
# Usage: ./create-release.sh <tag> <title> <notes-file> <asset-file> [--prerelease]

set -e

TAG="$1"
TITLE="$2"
NOTES_FILE="$3"
ASSET_FILE="$4"
PRERELEASE="$5"

if [ -z "$TAG" ] || [ -z "$TITLE" ] || [ -z "$NOTES_FILE" ] || [ -z "$ASSET_FILE" ]; then
    echo "Usage: ./create-release.sh <tag> <title> <notes-file> <asset-file> [--prerelease]"
    exit 1
fi

# Build the gh release create command
CMD="gh release create \"$TAG\" --title \"$TITLE\""

# Add notes file
if [ -f "$NOTES_FILE" ]; then
    CMD="$CMD --notes-file \"$NOTES_FILE\""
else
    CMD="$CMD --notes \"Release $TAG\""
fi

# Add prerelease flag if specified
if [ "$PRERELEASE" = "--prerelease" ]; then
    CMD="$CMD --prerelease"
fi

# Add asset file
if [ -f "$ASSET_FILE" ]; then
    CMD="$CMD \"$ASSET_FILE\""
fi

# Execute the command
eval "$CMD"

echo "Release $TAG created successfully!"
