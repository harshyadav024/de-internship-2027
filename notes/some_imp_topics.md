# Day 11 — Relational Design: Keys, Constraints, and Normalisation

## 1. PostgreSQL Constraints (with Examples)

Imagine creating a `products` and `orders` table:

```sql
CREATE TABLE products (
    product_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- PK: Unique + Not Null
    product_name VARCHAR(100) NOT NULL,                        -- Cannot be empty
    sku          VARCHAR(20) NOT NULL UNIQUE,                  -- No two products share the same SKU
    price        NUMERIC(10,2) NOT NULL CHECK (price > 0)      -- Blocks negative or zero prices
);

CREATE TABLE orders (
    order_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INT NOT NULL REFERENCES products(product_id) ON DELETE RESTRICT
);
```

- **`NOT NULL`**: Prevents a column from being left empty.
  - *Blocked:* `INSERT INTO products (product_name, sku, price) VALUES (NULL, 'SKU-1', 500);`
- **`UNIQUE`**: Ensures no two rows have the exact same value in that column.
  - *Allowed:* `('Mouse', 'SKU-1', 500)`
  - *Blocked:* `('Keyboard', 'SKU-1', 1200)` — fails because `'SKU-1'` already exists.
- **`CHECK`**: Enforces a custom condition that must evaluate to `TRUE`.
  - *Blocked:* `INSERT INTO products (product_name, sku, price) VALUES ('Cable', 'SKU-2', -100);` — fails because `-100 > 0` is FALSE.
- **`PRIMARY KEY` (PK)**: The official ID of a row (`UNIQUE` + `NOT NULL`). A table can only have **one** primary key.
- **`FOREIGN KEY` (FK)**: Links a column in one table to the Primary Key of another table.
  - *Blocked:* `INSERT INTO orders (product_id) VALUES (999);` — fails because `product_id = 999` doesn't exist in `products`.
- **`ON DELETE` Actions**:
  - **`RESTRICT`**: Blocks deleting a parent row if child rows exist (e.g., cannot delete product `1` if it has an order).
  - **`CASCADE`**: Automatically deletes all child rows when the parent row is deleted (e.g., deleting `order_id = 10` deletes all its `order_items`).
  - **`SET NULL`**: Keeps the child row, but sets its FK column to `NULL`.

---

## 2. Keys (with a Concrete Table Example)

Look at this `students` table:

| student_id | roll_no | email | full_name |
| :--- | :--- | :--- | :--- |
| 1 | 25/B18/025 | harsh@dtu.ac.in | Harsh |
| 2 | 25/B13/045 | kushagra@dtu.ac.in | Kushagra |

- **Super Key**: Any combo of columns that uniquely identifies a row.
  - *Examples:* `(student_id)`, `(roll_no)`, `(student_id, full_name)`, `(student_id, email, full_name)`.
- **Candidate Key**: A *minimal* super key (no extra columns).
  - *Examples:* `student_id`, `roll_no`, `email`. *(NOT `(student_id, full_name)` because `full_name` isn't needed for uniqueness.)*
- **Primary Key**: The **one** candidate key chosen as the main ID.
  - *Example:* `student_id`.
- **Surrogate Key**: An auto-generated ID with no real-world meaning (`1, 2, 3...`).
  - *Example:* `student_id`. Even if an email changes, `student_id = 1` stays the same.
- **Composite Key**: Two or more columns together acting as a PK.
  - *Example:* In `order_items(order_id, product_id, qty)`, neither column is unique alone, so **`(order_id, product_id)`** together is the Composite Key.
- **Foreign Key**: A column pointing to another table's PK.
  - *Example:* `orders.student_id` pointing to `students.student_id`.

---

## 3. The 3 Data Anomalies (with One Messy Table)

Look at this flat `orders_flat` table:

| order_id | customer_id | customer_name | product_id | product_name | seller_city |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 101 | C1 | Harsh | P1 | Gloves | Delhi |
| 102 | C2 | Kushagra | P1 | Gloves | Delhi |

- **Insert Anomaly**: You cannot add a new product (`P2`, Jump Rope) until someone actually buys it, because `order_id` and `customer_id` are required.
- **Update Anomaly**: If the seller of `Gloves` (`P1`) moves from **Delhi** to **Mumbai**, you have to update every single row. Missing one row causes inconsistent data.
- **Delete Anomaly**: If Kushagra (`C2`) cancels order `102` and you delete that row, you accidentally wipe out Kushagra's `customer_id` and `customer_name` from the database.

---

## 4. Normalisation: 0NF → 1NF → 2NF → 3NF

### Step 0: Unnormalised (0NF)

| order_id | customer_name | products |
| :--- | :--- | :--- |
| 101 | Harsh | Gloves, Hand Wraps |

*Problem:* Two values (`Gloves, Hand Wraps`) crammed into one cell.

### Step 1: 1NF ("One cell, one value")

| order_id | product_id | customer_name | product_name | seller_id | seller_city |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 101 | P1 | Harsh | Gloves | S1 | Delhi |
| 101 | P2 | Harsh | Hand Wraps | S1 | Delhi |

*Fix:* Every cell has a single atomic value. Composite Primary Key is `(order_id, product_id)`.

### Step 2: 2NF ("No partial dependencies")
- `product_name` depends only on `product_id` (not `order_id`).
- `customer_name` depends only on `order_id` (not `product_id`).

*Fix:* Split into 3 tables:
1. `orders(order_id, customer_id, customer_name)`
2. `products(product_id, product_name, seller_id, seller_city)`
3. `order_items(order_id, product_id)`

### Step 3: 3NF ("No transitive dependencies")
- In `orders`: `order_id` → `customer_id` → `customer_name`
- In `products`: `product_id` → `seller_id` → `seller_city`

*Fix:* Pull `customers` and `sellers` out into their own tables:
1. `customers(customer_id, customer_name)`
2. `sellers(seller_id, seller_city)`
3. `products(product_id, product_name, seller_id)`
4. `orders(order_id, customer_id)`
5. `order_items(order_id, product_id)`

---

## 5. Cardinality & ER Diagrams

| Relationship | Meaning | Example | SQL Implementation |
| :--- | :--- | :--- | :--- |
| **1 : 1** | One row matches exactly one row | `employee` ↔ `passport` | `UNIQUE` Foreign Key on one table |
| **1 : N** | One parent matches many children | `customer` → `orders` | Foreign Key on the **"Many"** (`orders`) side |
| **M : N** | Many rows match many rows | `orders` ↔ `products` | Junction table (`order_items`) with two Foreign Keys |
