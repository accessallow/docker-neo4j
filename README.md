# 🐳 Portable Neo4j Docker Database

A self-contained Neo4j 5 setup. Clone the repo, run the scripts — nothing gets installed outside this folder.

---

## 📁 Project Structure

```
neo4j-docker/
├── Dockerfile                    # Custom Neo4j image
├── docker-compose.yml            # Container + volume definitions
├── seed.cypher                   # Northwind sample database (loaded on first run)
├── docker-entrypoint-seed.sh     # Seeds DB on first run only
├── build-image.sh                # Rebuild the Docker image
├── run-neo4j.sh                  # Start the container
├── db-logs.sh                    # Stream live container logs
├── stop-neo4j.sh                 # Stop the container
├── cleanup.sh                    # Destroy everything
└── README.md
```

---

## 🚀 Quick Start

```bash
sudo ./build-image.sh
sudo ./run-neo4j.sh
```

Then open **http://localhost:7474** — login with `neo4j / password123`.

> **Note:** On first run the container pulls Northwind CSVs from `data.neo4j.com` to seed the database. Internet access is required for this one-time step only.

---

## 🔧 Commands

| Script | What it does |
|---|---|
| `sudo ./build-image.sh` | Clean rebuild of the Docker image (no cache) |
| `sudo ./run-neo4j.sh` | Start the container in detached mode |
| `sudo ./db-logs.sh` | Stream live container logs (Ctrl+C to exit) |
| `sudo ./stop-neo4j.sh` | Stop the container — **data is preserved** |
| `sudo ./cleanup.sh` | ⚠️ Destroy container, image, and **all data** |

All scripts use `cd "$(dirname "$0")"` so they work correctly regardless of which directory you call them from.

---

## 💾 Persistence

Data lives in named Docker volumes, separate from the image:

| Situation | Data preserved? |
|---|---|
| Stop → Start | ✅ Yes |
| Machine reboot | ✅ Yes |
| `build-image.sh` (image rebuild) | ✅ Yes |
| `cleanup.sh` | ❌ No — volumes explicitly deleted |

---

## 🛒 Sample Database — Northwind

The classic Northwind retail dataset, preloaded on first run. Subsequent starts skip seeding and use your existing data.

**Node labels:**

| Label | Count | Description |
|---|---|---|
| `Product` | 77 | Food products with price and stock info |
| `Category` | 8 | e.g. Beverages, Seafood, Condiments |
| `Supplier` | 29 | Companies supplying the products |
| `Customer` | 93 | Buying companies worldwide |
| `Order` | 830 | Customer orders |
| `Employee` | 9 | Staff with a reporting hierarchy |

**Relationships:** `PART_OF`, `SUPPLIES`, `PURCHASED`, `ORDERS`, `SOLD`, `REPORTS_TO`

---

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

---

## 🔄 Full Reset

Wipe everything and re-seed from scratch:

```bash
sudo ./cleanup.sh
sudo ./build-image.sh
sudo ./run-neo4j.sh
```