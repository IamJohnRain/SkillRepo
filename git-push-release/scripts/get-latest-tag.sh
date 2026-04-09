#!/bin/bash
# Get the latest git tag
# Usage: ./get-latest-tag.sh

set -e

# Get the latest tag, or return v0.0.0 if no tags exist
LATEST_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "v0.0.0")

echo "$LATEST_TAG"
