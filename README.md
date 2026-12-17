# Portable Neo4j Docker Database

A self-contained Neo4j 5 + APOC environment, pre-seeded with the Northwind graph. Clone, run two scripts, start querying.

![Neo4j](https://img.shields.io/badge/Neo4j-5.18%20Community-4581C3?logo=neo4j&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Cypher](https://img.shields.io/badge/Cypher-query%20language-008CC1)
![Bash](https://img.shields.io/badge/Bash-scripts-4EAA25?logo=gnubash&logoColor=white)

## Overview

A disposable, reproducible Neo4j instance for local development, demos and learning Cypher. Nothing
is installed outside this folder: the database runs in a container, data lives in named Docker
volumes, and a custom entrypoint seeds the Northwind sample dataset exactly once on first start.

## Features

- **Neo4j 5.18 Community** with the **APOC** plugin enabled (`apoc.*` procedures allow-listed).
- **Seed-once entrypoint** – `docker-entrypoint-seed.sh` starts Neo4j, waits until `cypher-shell`
  responds, loads `seed.cypher`, and writes a `.seeded` flag so later starts skip seeding.
- **Version-tolerant** – the wrapper auto-discovers the image's own `docker-entrypoint.sh`, so it
  keeps working across Neo4j image versions.
- **Persistent named volumes** for data, logs, import and plugins.
- **Tuned heap** (512 MB initial, 1 GB max) suitable for a laptop.
- **Helper scripts** for build, run, logs, stop and a confirmed full cleanup; every script `cd`s to its
  own folder, so it can be called from anywhere.

## Tech Stack

| Component  | Details                                   |
| ---------- | ----------------------------------------- |
| Database   | Neo4j 5.18 Community, APOC                |
| Container  | Docker, Docker Compose                    |
| Seed data  | Northwind graph (Cypher `LOAD CSV`)        |
| Scripting  | Bash                                      |

## Project Structure

```
docker-neo4j/
├── Dockerfile                    # Custom image based on neo4j:5.18-community
├── docker-compose.yml            # Container, ports and named volumes
├── seed.cypher                   # Northwind sample database (loaded on first run)
├── docker-entrypoint-seed.sh     # Seeds the DB on first run only
├── build-image.sh                # Rebuild the Docker image (no cache)
├── run-neo4j.sh                  # Start the container
├── db-logs.sh                    # Stream live container logs
├── stop-neo4j.sh                 # Stop the container
├── cleanup.sh                    # Destroy container, image and volumes
└── README.md
```

## Quick Start

**Prerequisites:** Docker with the Compose plugin.

```bash
sudo ./build-image.sh
sudo ./run-neo4j.sh
```

| Endpoint        | Address                   |
| --------------- | ------------------------- |
| Neo4j Browser   | http://localhost:7474     |
| Bolt            | `bolt://localhost:7687`   |
| Credentials     | `neo4j` / `password123`   |

> **Note:** on first run the container pulls the Northwind CSVs from `data.neo4j.com` to seed the
> database. Internet access is required for this one-time step only.

> **Security:** the default credentials are meant for local development only. Change `NEO4J_AUTH`
> in the `Dockerfile`, `docker-compose.yml` and `docker-entrypoint-seed.sh` before exposing the
> container anywhere else.

## Commands

| Script                  | What it does                                   |
| ----------------------- | ---------------------------------------------- |
| `sudo ./build-image.sh` | Clean rebuild of the Docker image (no cache)   |
| `sudo ./run-neo4j.sh`   | Start the container in detached mode           |
| `sudo ./db-logs.sh`     | Stream live container logs (Ctrl+C to exit)    |
| `sudo ./stop-neo4j.sh`  | Stop the container – **data is preserved**     |
| `sudo ./cleanup.sh`     | Destroy container, image and **all data** (asks for confirmation) |

## Persistence

Data lives in named Docker volumes (`neo4j_local_data`, `neo4j_local_logs`, `neo4j_local_import`,
`neo4j_local_plugins`), separate from the image:

| Situation                          | Data preserved? |
| ---------------------------------- | --------------- |
| Stop, then start                   | Yes             |
| Machine reboot                     | Yes             |
| `build-image.sh` (image rebuild)   | Yes             |
| `cleanup.sh`                       | No – volumes are deleted |

## Sample Database: Northwind

The classic Northwind retail dataset, preloaded on first run with uniqueness constraints on every
entity id. Subsequent starts skip seeding and use your existing data.

**Node labels**

| Label      | Count | Description                              |
| ---------- | ----- | ---------------------------------------- |
| `Product`  | 77    | Food products with price and stock info  |
| `Category` | 8     | e.g. Beverages, Seafood, Condiments      |
| `Supplier` | 29    | Companies supplying the products         |
| `Customer` | 93    | Buying companies worldwide               |
| `Order`    | 830   | Customer orders                          |
| `Employee` | 9     | Staff with a reporting hierarchy         |

**Relationships:** `PART_OF`, `SUPPLIES`, `PURCHASED`, `ORDERS`, `SOLD`, `REPORTS_TO`

```mermaid
graph LR
    Supplier -- SUPPLIES --> Product
    Product -- PART_OF --> Category
    Customer -- PURCHASED --> Order
    Order -- ORDERS --> Product
    Employee -- SOLD --> Order
    Employee -- REPORTS_TO --> Employee
```

### Starter queries

```cypher
// All products and their categories
MATCH (p:Product)-[:PART_OF]->(c:Category)
RETURN p.productName, c.categoryName
ORDER BY c.categoryName;

// Suppliers of Seafood products
MATCH (s:Supplier)-[:SUPPLIES]->(p:Product)-[:PART_OF]->(c:Category {categoryName:'Seafood'})
RETURN s.companyName, p.productName;

// Top 5 customers by number of orders
MATCH (c:Customer)-[:PURCHASED]->(o:Order)
RETURN c.companyName, count(o) AS orders
ORDER BY orders DESC LIMIT 5;

// Employee reporting hierarchy
MATCH (e:Employee)-[:REPORTS_TO*]->(boss:Employee)
RETURN e.firstName + ' ' + e.lastName AS employee,
       boss.firstName + ' ' + boss.lastName AS reportsTo;

// Revenue per product category
MATCH (o:Order)-[r:ORDERS]->(p:Product)-[:PART_OF]->(c:Category)
RETURN c.categoryName, round(sum(r.unitPrice * r.quantity * (1 - r.discount))) AS revenue
ORDER BY revenue DESC;
```

## Full Reset

Wipe everything and re-seed from scratch:

```bash
sudo ./cleanup.sh
sudo ./build-image.sh
sudo ./run-neo4j.sh
```

---

Built by [Pankaj Tiwari](https://github.com/accessallow) · [Portfolio](https://accessallow.github.io)
