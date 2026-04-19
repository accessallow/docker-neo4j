#!/bin/bash
# Usage: sudo bash cleanup.sh
# Stops and PERMANENTLY removes the container, image, and all data volumes.

set -e
cd "$(dirname "$0")"

echo "⚠️   This will destroy the container, image, and ALL stored data."
read -r -p "Are you sure? [y/N] " confirm
if [[ "$confirm" =~ ^[Yy]$ ]]; then
    echo "🗑️   Stopping and removing container..."
    docker compose down --volumes --remove-orphans 2>/dev/null || true

    echo "🗑️   Removing image neo4j-local:latest..."
    docker rmi neo4j-local:latest 2>/dev/null || echo "   (image not found, skipping)"

    echo "🗑️   Removing named volumes..."
    docker volume rm neo4j_local_data neo4j_local_logs neo4j_local_import neo4j_local_plugins 2>/dev/null || true

    echo "✅  Cleanup complete."
else
    echo "❌  Cleanup cancelled."
fi
