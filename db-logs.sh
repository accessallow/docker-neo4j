#!/bin/bash
# Usage: sudo bash db-logs.sh
# Streams live logs from the running Neo4j container. Ctrl+C to exit.

echo "📋  Streaming logs for neo4j-local  (Ctrl+C to exit)..."
docker logs -f neo4j-local
