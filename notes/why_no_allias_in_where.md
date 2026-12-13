In PostgreSQL (and SQL generally), you cannot use a `SELECT` alias inside `WHERE` because **SQL executes the WHERE clause before the SELECT clause.**

Let's understand with an example.

### **1. Consider this table:&#x20;**`students`

| name  | marks |
| ----- | ----- |
| Rahul | 85    |
| Aman  | 45    |
| Priya | 90    |
| Karan | 35    |

Suppose you write:

```
SELECT
    name,
    marks * 2 AS double_marks
FROM students
WHERE double_marks > 100;
```



Error

&#x20;PostgreSQL will give an error because `double_marks` doesn't exist yet when `WHERE` executes.



### **2. Why does this happen?**

SQL logically processes clauses in this order:

**1. FROM** — Select the table

**2. WHERE** — Filter rows

**3. GROUP BY** — Group rows

**4. HAVING** — Filter groups

**5. SELECT** — Calculate columns and aliases

**6. ORDER BY** — Sort results

Logical SQL execution order (simplified).

So, `WHERE` runs before `SELECT`. That's why the alias isn't available.

### **3. How to solve it?**

**Method 1: Repeat the calculation**

```
SELECT
    name,
    marks * 2 AS double_marks
FROM students
WHERE marks * 2 > 100;
```

**Method 2: Use a subquery**

```
SELECT *
FROM (
    SELECT
        name,
        marks * 2 AS double_marks
    FROM students
) AS result
WHERE double_marks > 100;
```

Now `double_marks` is an actual column of the subquery result, so you can use it in the outer `WHERE`.

### **4. Important interview point**

| Clause   | Can use SELECT alias?          |
| -------- | ------------------------------ |
| WHERE    | ❌ No                           |
| GROUP BY | ✅ Yes (PostgreSQL supports it) |
| HAVING   | ❌ No                           |
| ORDER BY | ✅ Yes                          |

**Remember this:**

- `WHERE` filters individual rows before SELECT.
- `HAVING` filters groups after aggregation.
- `ORDER BY` can use SELECT aliases.
