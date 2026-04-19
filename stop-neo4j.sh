#!/bin/bash
# Usage: sudo bash stop-neo4j.sh
# Gracefully stops the Neo4j container. Data in volumes is preserved.

set -e
cd "$(dirname "$0")"

echo "🛑  Stopping Neo4j container..."
docker compose stop
echo "✅  Container stopped. Your data is safe."
