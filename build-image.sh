#!/bin/bash
# Usage: sudo bash build-image.sh
# Cleanly rebuilds the neo4j-local Docker image from scratch.

set -e
cd "$(dirname "$0")"

echo "🔨  Building neo4j-local:latest (no cache)..."
docker build --no-cache -t neo4j-local:latest .
echo "✅  Image built successfully."
