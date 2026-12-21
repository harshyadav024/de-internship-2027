# PostgreSQL – Window Functions & Date/Time Functions

# PART 1: WINDOW FUNCTIONS

## 1. What are Window Functions?

Window functions perform calculations across a group of related rows without combining them into a single row.

Unlike `GROUP BY`, window functions keep every individual row in the output.

### Basic Syntax

```sql
FUNCTION_NAME() OVER (
    PARTITION BY column_name
    ORDER BY column_name
)
```

- `FUNCTION_NAME()` – The window function to perform.
- `PARTITION BY` – Divides rows into groups.
- `ORDER BY` – Defines the order of rows inside each group.
- `OVER()` – Defines the window on which the function works.

### Example Table: employees

| employee_id | name | department | salary |
|---|---|---|---|
| 1 | Rahul | IT | 50000 |
| 2 | Aman | IT | 60000 |
| 3 | Priya | HR | 45000 |
| 4 | Neha | HR | 55000 |

---

## 2. ROW_NUMBER()

Assigns a unique sequential number to each row.

### Syntax

```sql
ROW_NUMBER() OVER (
    PARTITION BY department
    ORDER BY salary DESC
)
```

### Example

```sql
SELECT
    name,
    department,
    salary,
    ROW_NUMBER() OVER (
        PARTITION BY department
        ORDER BY salary DESC
    ) AS row_num
FROM employees;
```

### Output

| name | department | salary | row_num |
|---|---|---|---|
| Aman | IT | 60000 | 1 |
| Rahul | IT | 50000 | 2 |
| Neha | HR | 55000 | 1 |
| Priya | HR | 45000 | 2 |

**Use cases:**
- Finding the latest order.
- Finding the first order.
- Removing duplicate records.
- Finding top N records.

---

## 3. RANK()

Assigns ranks to rows.

If two rows have the same value, they receive the same rank. The next rank is skipped.

```sql
SELECT
    name,
    salary,
    RANK() OVER (
        ORDER BY salary DESC
    ) AS salary_rank
FROM employees;
```

Example ranking:

| name | salary | rank |
|---|---|---|
| Aman | 60000 | 1 |
| Neha | 55000 | 2 |
| Rahul | 50000 | 3 |
| Priya | 45000 | 4 |

If two employees have the same salary, both get the same rank and the next rank is skipped.

---

## 4. DENSE_RANK()

Works like `RANK()`, but does not skip ranks.

```sql
SELECT
    name,
    salary,
    DENSE_RANK() OVER (
        ORDER BY salary DESC
    ) AS salary_rank
FROM employees;
```

Example:

| name | salary | dense_rank |
|---|---|---|
| Aman | 60000 | 1 |
| Neha | 55000 | 2 |
| Rahul | 50000 | 3 |
| Priya | 50000 | 3 |

The next rank would be 4, not 5.

### Difference between ROW_NUMBER, RANK and DENSE_RANK

| Function | Handles ties | Skips ranks |
|---|---|---|
| ROW_NUMBER | Gives different numbers | No |
| RANK | Same rank | Yes |
| DENSE_RANK | Same rank | No |

---

## 5. PARTITION BY

Divides rows into groups and performs calculations separately for each group.

```sql
SELECT
    name,
    department,
    salary,
    AVG(salary) OVER (
        PARTITION BY department
    ) AS department_avg
FROM employees;
```

Every employee gets the average salary of their department.

**Remember:**
- `PARTITION BY` does not remove rows.
- It works similarly to grouping, but keeps individual records.

---

## 6. ORDER BY inside OVER()

Controls the order in which the window function processes rows.

```sql
SELECT
    name,
    salary,
    SUM(salary) OVER (
        ORDER BY salary
    ) AS running_salary
FROM employees;
```

This calculates a running total of salaries.

---

## 7. LAG()

Returns a value from the previous row.

### Syntax

```sql
LAG(column_name, offset, default_value)
OVER (
    ORDER BY column_name
)
```

- `column_name` – Column whose previous value is needed.
- `offset` – How many rows backward (default 1).
- `default_value` – Value if no previous row exists (default NULL).

### Example

```sql
SELECT
    order_date,
    amount,
    LAG(amount) OVER (
        ORDER BY order_date
    ) AS previous_amount
FROM orders;
```

### Output

| order_date | amount | previous_amount |
|---|---|---|
| 2026-01-01 | 100 | NULL |
| 2026-01-02 | 200 | 100 |
| 2026-01-03 | 150 | 200 |

**Use cases:**
- Comparing current sales with previous sales.
- Finding changes in prices.
- Comparing consecutive orders.

---

## 8. LEAD()

Returns a value from the next row.

```sql
SELECT
    order_date,
    amount,
    LEAD(amount) OVER (
        ORDER BY order_date
    ) AS next_amount
FROM orders;
```

### Output

| order_date | amount | next_amount |
|---|---|---|
| 2026-01-01 | 100 | 200 |
| 2026-01-02 | 200 | 150 |
| 2026-01-03 | 150 | NULL |

**Remember:**
- `LAG()` = Previous row.
- `LEAD()` = Next row.

---

## 9. Running Total

A running total calculates the cumulative sum as we move through rows.

### Example

```sql
SELECT
    order_date,
    amount,
    SUM(amount) OVER (
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_total
FROM orders;
```

### Output

| order_date | amount | running_total |
|---|---|---|
| Jan 1 | 100 | 100 |
| Jan 2 | 200 | 300 |
| Jan 3 | 150 | 450 |
| Jan 4 | 250 | 700 |

### Explanation

- `UNBOUNDED PRECEDING` – Start from the first row.
- `CURRENT ROW` – End at the current row.

---

## 10. Moving Average

A moving average calculates the average of a fixed number of recent rows.

### Example: 3-row moving average

```sql
SELECT
    order_date,
    amount,
    AVG(amount) OVER (
        ORDER BY order_date
        ROWS BETWEEN 2 PRECEDING
        AND CURRENT ROW
    ) AS moving_avg
FROM orders;
```

### Explanation

- `2 PRECEDING` – Take the previous 2 rows.
- `CURRENT ROW` – Include the current row.
- Total = 3 rows.

For example:

| amount | moving_avg |
|---|---|
| 100 | 100 |
| 200 | 150 |
| 300 | 200 |
| 400 | 300 |

---

## 11. Window Frames

A window frame defines which rows are included in a window calculation for the current row.

### Important keywords

| Keyword | Meaning |
|---|---|
| UNBOUNDED PRECEDING | From the first row |
| N PRECEDING | N rows before current row |
| CURRENT ROW | Current row |
| N FOLLOWING | N rows after current row |
| UNBOUNDED FOLLOWING | Until the last row |

### Common window frames

**A. Running total**

```sql
SUM(amount) OVER (
    ORDER BY order_date
    ROWS BETWEEN UNBOUNDED PRECEDING
    AND CURRENT ROW
)
```

**B. Moving average of 3 rows**

```sql
AVG(amount) OVER (
    ORDER BY order_date
    ROWS BETWEEN 2 PRECEDING
    AND CURRENT ROW
)
```

**C. Entire partition**

```sql
SUM(amount) OVER (
    PARTITION BY customer_id
    ROWS BETWEEN UNBOUNDED PRECEDING
    AND UNBOUNDED FOLLOWING
)
```

### ROWS vs RANGE

- `ROWS` – Counts physical rows.
- `RANGE` – Considers the values of the ORDER BY column and its peer rows.

For beginner running totals, prefer `ROWS` with an explicit frame.

---

## 12. FIRST_VALUE()

Returns the first value in the window frame.

```sql
SELECT
    name,
    department,
    salary,
    FIRST_VALUE(salary) OVER (
        PARTITION BY department
        ORDER BY salary DESC
    ) AS highest_salary
FROM employees;
```

---

## 13. LAST_VALUE()

Returns the last value in the current window frame.

```sql
SELECT
    name,
    department,
    salary,
    LAST_VALUE(salary) OVER (
        PARTITION BY department
        ORDER BY salary
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
    ) AS highest_salary
FROM employees;
```

**Important:** `LAST_VALUE()` often needs an explicit frame. Otherwise, the default frame may end at the current row or its peers.

---

## 14. NTILE()

Divides rows into a specified number of approximately equal groups.

```sql
SELECT
    name,
    salary,
    NTILE(4) OVER (
        ORDER BY salary DESC
    ) AS salary_group
FROM employees;
```

Divides employees into 4 groups (quartiles).

---

# PART 2: DATE AND TIME FUNCTIONS

## 1. PostgreSQL Date and Time Data Types

| Data type | Meaning | Example |
|---|---|---|
| DATE | Stores date | 2026-12-21 |
| TIME | Stores time | 14:30:00 |
| TIMESTAMP | Date + time | 2026-12-21 14:30:00 |
| TIMESTAMPTZ | Timestamp with time zone | 2026-12-21 14:30:00+05:30 |
| INTERVAL | Stores duration | 5 days |

---

## 2. CURRENT_DATE

Returns the current date.

```sql
SELECT CURRENT_DATE;
```

Example output:

```text
2026-12-21
```

---

## 3. CURRENT_TIME

Returns the current time with time zone information.

```sql
SELECT CURRENT_TIME;
```

---

## 4. NOW()

Returns the current transaction timestamp.

```sql
SELECT NOW();
```

Example output:

```text
2026-12-21 14:30:00+05:30
```

**Difference:**

- `CURRENT_DATE` = Current date.
- `CURRENT_TIME` = Current time.
- `NOW()` = Current date and time.

---

## 5. AGE()

Calculates the difference between two dates as an interval.

```sql
SELECT AGE(
    DATE '2026-12-21',
    DATE '2020-12-21'
);
```

Output:

```text
6 years
```

You can also calculate age from today's date:

```sql
SELECT AGE(CURRENT_DATE, DATE '2004-05-15');
```

---

## 6. EXTRACT()

Extracts a specific part of a date or timestamp.

### Syntax

```sql
EXTRACT(field FROM date_column)
```

### Examples

```sql
SELECT EXTRACT(YEAR FROM order_date)
FROM orders;
```

```sql
SELECT EXTRACT(MONTH FROM order_date)
FROM orders;
```

```sql
SELECT EXTRACT(DAY FROM order_date)
FROM orders;
```

Other useful fields:

| Field | Meaning |
|---|---|
| YEAR | Year |
| MONTH | Month |
| DAY | Day |
| HOUR | Hour |
| MINUTE | Minute |
| SECOND | Second |
| DOW | Day of week (Sunday = 0) |
| ISODOW | Day of week (Monday = 1) |
| QUARTER | Quarter |
| WEEK | Week number |

### Practical Example

Find total orders for each month:

```sql
SELECT
    EXTRACT(MONTH FROM order_date) AS month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY EXTRACT(MONTH FROM order_date)
ORDER BY month;
```

---

## 7. DATE_PART()

Another way to extract a date component.

```sql
SELECT DATE_PART('year', order_date)
FROM orders;
```

Examples:

```sql
SELECT DATE_PART('month', order_date)
FROM orders;
```

```sql
SELECT DATE_PART('day', order_date)
FROM orders;
```

`EXTRACT()` and `DATE_PART()` perform similar operations.

---

## 8. DATE_TRUNC()

Rounds a date or timestamp down to the beginning of a specified period.

### Syntax

```sql
DATE_TRUNC('field', timestamp_column)
```

### Examples

```sql
SELECT DATE_TRUNC('month', order_date)
FROM orders;
```

Returns the beginning of the month.

```sql
SELECT DATE_TRUNC('year', order_date)
FROM orders;
```

Returns the beginning of the year.

```sql
SELECT DATE_TRUNC('day', order_date)
FROM orders;
```

Returns the beginning of the day.

### Practical Example: Monthly Sales

```sql
SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(amount) AS total_sales
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
```

---

## 9. INTERVAL

Used to add or subtract time from dates and timestamps.

### Add days

```sql
SELECT CURRENT_DATE + INTERVAL '7 days';
```

### Subtract days

```sql
SELECT CURRENT_DATE - INTERVAL '7 days';
```

### Add months

```sql
SELECT CURRENT_DATE + INTERVAL '2 months';
```

### Add years

```sql
SELECT CURRENT_DATE + INTERVAL '1 year';
```

### Add hours

```sql
SELECT NOW() + INTERVAL '5 hours';
```

### Other examples

```sql
SELECT NOW() - INTERVAL '30 minutes';
SELECT NOW() + INTERVAL '2 weeks';
SELECT NOW() - INTERVAL '1 year';
```

---

## 10. TO_CHAR()

Converts a date or timestamp into formatted text.

### Syntax

```sql
TO_CHAR(date_column, 'format')
```

### Examples

```sql
SELECT TO_CHAR(order_date, 'YYYY-MM-DD')
FROM orders;
```

```sql
SELECT TO_CHAR(order_date, 'DD-MM-YYYY')
FROM orders;
```

```sql
SELECT TO_CHAR(order_date, 'Month')
FROM orders;
```

```sql
SELECT TO_CHAR(order_date, 'Day')
FROM orders;
```

### Important format codes

| Code | Meaning |
|---|---|
| YYYY | Four-digit year |
| YY | Two-digit year |
| MM | Month number |
| Month | Full month name |
| Mon | Short month name |
| DD | Day |
| HH24 | 24-hour format |
| HH12 | 12-hour format |
| MI | Minutes |
| SS | Seconds |
| AM | AM/PM |

---

## 11. TO_DATE()

Converts text into a DATE value.

```sql
SELECT TO_DATE('21-12-2026', 'DD-MM-YYYY');
```

Useful when importing dates stored as text.

---

## 12. TO_TIMESTAMP()

Converts text into a timestamp.

```sql
SELECT TO_TIMESTAMP(
    '21-12-2026 14:30:00',
    'DD-MM-YYYY HH24:MI:SS'
);
```

---

## 13. EXTRACTING DIFFERENCE BETWEEN DATES

### Difference in days

```sql
SELECT
    DATE '2026-12-21' - DATE '2026-12-01';
```

Output:

```text
20
```

### Difference as an interval

```sql
SELECT
    TIMESTAMP '2026-12-21 14:00:00'
    - TIMESTAMP '2026-12-20 10:00:00';
```

Output:

```text
1 day 04:00:00
```

---

## 14. FILTERING RECORDS USING DATES

### Orders from the last 30 days

```sql
SELECT *
FROM orders
WHERE order_date >= CURRENT_DATE - INTERVAL '30 days';
```

### Orders from a particular year

```sql
SELECT *
FROM orders
WHERE order_date >= DATE '2026-01-01'
AND order_date < DATE '2027-01-01';
```

### Orders between two dates

```sql
SELECT *
FROM orders
WHERE order_date BETWEEN DATE '2026-01-01'
AND DATE '2026-12-31';
```

**Important:** For timestamp columns, prefer a half-open date range using `>=` and `<` so you include the entire ending day.

---

## 15. Finding the Difference Between Consecutive Orders

Combines window functions and date functions.

```sql
SELECT
    customer_id,
    order_date,
    LAG(order_date) OVER (
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS previous_order_date,

    order_date - LAG(order_date) OVER (
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS days_difference

FROM orders;
```

This calculates how many days passed between consecutive orders for each customer.

---

# PART 3: QUICK REVISION

## Window Functions

| Function | Purpose |
|---|---|
| ROW_NUMBER() | Unique row numbering |
| RANK() | Ranking with skipped ranks |
| DENSE_RANK() | Ranking without skipped ranks |
| LAG() | Previous row value |
| LEAD() | Next row value |
| SUM() OVER() | Running or partition total |
| AVG() OVER() | Moving or partition average |
| FIRST_VALUE() | First value |
| LAST_VALUE() | Last value |
| NTILE() | Divide rows into groups |

## Date and Time Functions

| Function | Purpose |
|---|---|
| CURRENT_DATE | Current date |
| CURRENT_TIME | Current time |
| NOW() | Current transaction timestamp |
| AGE() | Difference between dates |
| EXTRACT() | Extract date component |
| DATE_PART() | Extract date component |
| DATE_TRUNC() | Round down to period start |
| INTERVAL | Add or subtract time |
| TO_CHAR() | Format date as text |
| TO_DATE() | Convert text to date |
| TO_TIMESTAMP() | Convert text to timestamp |

## Most Important Things to Remember

1. `PARTITION BY` creates groups without removing rows.
2. `ORDER BY` inside `OVER()` determines row sequence.
3. `LAG()` looks backwards; `LEAD()` looks forwards.
4. `ROW_NUMBER()` always gives unique row numbers.
5. `RANK()` skips ranks when ties occur.
6. `DENSE_RANK()` does not skip ranks.
7. `ROWS BETWEEN` defines a window frame.
8. `DATE_TRUNC()` is useful for monthly and yearly analysis.
9. `EXTRACT()` is useful for getting year, month and day.
10. `INTERVAL` is useful for date calculations.
11. `TO_CHAR()` returns formatted text, not a date.
12. Use `TIMESTAMPTZ` when timezone-aware timestamps matter.
