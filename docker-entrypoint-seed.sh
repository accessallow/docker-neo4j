#!/bin/bash
set -e

SEED_FLAG="/data/databases/.seeded"

# Auto-discover the real Neo4j entrypoint — works across image versions
NEO4J_ENTRYPOINT=$(find / -name "docker-entrypoint.sh" 2>/dev/null \
    | grep -v "docker-entrypoint-seed.sh" \
    | head -1)

if [ -z "$NEO4J_ENTRYPOINT" ]; then
    echo "❌  Could not find Neo4j docker-entrypoint.sh — aborting."
    exit 1
fi

echo "▶️   Using entrypoint: $NEO4J_ENTRYPOINT"
"$NEO4J_ENTRYPOINT" neo4j &
NEO4J_PID=$!

if [ ! -f "$SEED_FLAG" ]; then
    echo "⏳  Waiting for Neo4j to be ready before seeding..."
    for i in $(seq 1 60); do
        if cypher-shell -u neo4j -p password123 "RETURN 1" > /dev/null 2>&1; then
            echo "✔️   Neo4j is up."
            break
        fi
        echo "   ... attempt $i/60"
        sleep 3
    done

    echo "🌱  Seeding sample Northwind Graph database..."
    cypher-shell -u neo4j -p password123 --file /var/lib/neo4j/seed.cypher
    touch "$SEED_FLAG"
    echo "✅  Seeding complete."
else
    echo "✅  Database already seeded — skipping."
fi

wait $NEO4J_PID