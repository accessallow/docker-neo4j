// ─────────────────────────────────────────────────────────────
//  Northwind Graph Database
//  Source: https://github.com/neo4j-graph-examples/northwind
//
//  Node labels  : Product, Category, Supplier, Customer, Order, Employee
//  Relationships: PART_OF, SUPPLIES, PURCHASED, ORDERS, SOLD, REPORTS_TO
// ─────────────────────────────────────────────────────────────

// ── Constraints ──────────────────────────────────────────────
CREATE CONSTRAINT Product_productID   IF NOT EXISTS FOR (p:Product)  REQUIRE (p.productID)  IS UNIQUE;
CREATE CONSTRAINT Category_categoryID IF NOT EXISTS FOR (c:Category) REQUIRE (c.categoryID) IS UNIQUE;
CREATE CONSTRAINT Supplier_supplierID IF NOT EXISTS FOR (s:Supplier) REQUIRE (s.supplierID) IS UNIQUE;
CREATE CONSTRAINT Customer_customerID IF NOT EXISTS FOR (c:Customer) REQUIRE (c.customerID) IS UNIQUE;
CREATE CONSTRAINT Order_orderID       IF NOT EXISTS FOR (o:Order)    REQUIRE (o.orderID)    IS UNIQUE;
CREATE CONSTRAINT Employee_employeeID IF NOT EXISTS FOR (e:Employee) REQUIRE (e.employeeID) IS UNIQUE;

// ── Product catalog ──────────────────────────────────────────
LOAD CSV WITH HEADERS FROM "https://data.neo4j.com/northwind/products.csv" AS row
MERGE (n:Product {productID: row.productID})
SET n += row,
    n.unitPrice     = toFloat(row.unitPrice),
    n.unitsInStock  = toInteger(row.unitsInStock),
    n.unitsOnOrder  = toInteger(row.unitsOnOrder),
    n.reorderLevel  = toInteger(row.reorderLevel),
    n.discontinued  = (row.discontinued <> "0");

LOAD CSV WITH HEADERS FROM "https://data.neo4j.com/northwind/categories.csv" AS row
MERGE (n:Category {categoryID: row.categoryID})
SET n += row;

LOAD CSV WITH HEADERS FROM "https://data.neo4j.com/northwind/suppliers.csv" AS row
MERGE (n:Supplier {supplierID: row.supplierID})
SET n += row;

// ── Product → Category and Supplier → Product ────────────────
MATCH (p:Product), (c:Category)
WHERE p.categoryID = c.categoryID
MERGE (p)-[:PART_OF]->(c);

MATCH (p:Product), (s:Supplier)
WHERE p.supplierID = s.supplierID
MERGE (s)-[:SUPPLIES]->(p);

// ── Customers and Orders ─────────────────────────────────────
LOAD CSV WITH HEADERS FROM "https://data.neo4j.com/northwind/customers.csv" AS row
MERGE (n:Customer {customerID: row.customerID})
SET n += row;

LOAD CSV WITH HEADERS FROM "https://data.neo4j.com/northwind/orders.csv" AS row
MERGE (n:Order {orderID: row.orderID})
SET n += row;

MATCH (c:Customer), (o:Order)
WHERE c.customerID = o.customerID
MERGE (c)-[:PURCHASED]->(o);

// ── Order Details (Order → Product) ──────────────────────────
LOAD CSV WITH HEADERS FROM "https://data.neo4j.com/northwind/order-details.csv" AS row
MATCH (p:Product), (o:Order)
WHERE p.productID = row.productID AND o.orderID = row.orderID
MERGE (o)-[details:ORDERS]->(p)
SET details = row,
    details.quantity  = toInteger(row.quantity),
    details.unitPrice = toFloat(row.unitPrice),
    details.discount  = toFloat(row.discount);

// ── Employees ────────────────────────────────────────────────
LOAD CSV WITH HEADERS FROM "https://data.neo4j.com/northwind/employees.csv" AS row
MERGE (n:Employee {employeeID: row.employeeID})
SET n += row;

// ── Employee → Order (SOLD) ───────────────────────────────────
MATCH (o:Order), (e:Employee)
WHERE o.employeeID = e.employeeID
MERGE (e)-[:SOLD]->(o);

// ── Employee reporting hierarchy (REPORTS_TO) ─────────────────
MATCH (e1:Employee), (e2:Employee)
WHERE e1.reportsTo = e2.employeeID
MERGE (e1)-[:REPORTS_TO]->(e2);
