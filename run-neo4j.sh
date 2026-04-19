#!/bin/bash
# Usage: sudo bash run-neo4j.sh
# Starts the Neo4j container in detached mode. Data persists in named volumes.

set -e
cd "$(dirname "$0")"

echo "🚀  Starting Neo4j container..."
docker compose up -d
echo ""
echo "✅  Neo4j is running."
echo "   Browser : http://localhost:7474"
echo "   Bolt    : bolt://localhost:7687"
echo "   Auth    : neo4j / password123"
