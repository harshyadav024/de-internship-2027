SQL Notes – Joins and NULL Handling
1. What is a JOIN?
A JOIN is used to combine rows from two or more tables based on a related column between them.

Example:
- Students table contains student details.
- Marks table contains student marks.
- Both tables are connected using student_id.
General syntax:
SELECT columns
FROM table1
JOIN table2
ON table1.column = table2.column;


2. Types of SQL JOINs
A. INNER JOIN
Returns only those records that have matching values in both tables.
SELECT *
FROM students s
INNER JOIN marks m
ON s.id = m.student_id;


Key point: Non-matching records from both tables are excluded.
B. LEFT JOIN (LEFT OUTER JOIN)
Returns all records from the left table and matching records from the right table.

If no match exists, NULL values are returned for right-table columns.
SELECT *
FROM students s
LEFT JOIN marks m
ON s.id = m.student_id;


Key point: All rows from the left table are retained.
C. RIGHT JOIN (RIGHT OUTER JOIN)
Returns all records from the right table and matching records from the left table.

If no match exists, NULL values are returned for left-table columns.
SELECT *
FROM students s
RIGHT JOIN marks m
ON s.id = m.student_id;


Key point: All rows from the right table are retained.
D. FULL OUTER JOIN
Returns all records from both tables, whether matching or not.

Unmatched columns contain NULL values.
SELECT *
FROM students s
FULL OUTER JOIN marks m
ON s.id = m.student_id;


Key point: Includes matching and non-matching records from both tables.
E. CROSS JOIN
Returns the Cartesian product of two tables. Every row of the first table is combined with every row of the second table.
SELECT *
FROM students
CROSS JOIN marks;


Formula:
\[
\text{Total Rows}=M\times N
\]

Where M and N are the number of rows in the two tables.
F. SELF JOIN
A SELF JOIN is used to join a table with itself.

It is useful when records in the same table are related.

Example: Finding employees and their managers.
SELECT e.name AS employee,
       m.name AS manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.id;


3. Difference Between JOINs
JOIN	Records returned
INNER	Only matching rows
LEFT	All left + matching right
RIGHT	All right + matching left
FULL	All rows from both tables
CROSS	Every possible combination
SELF	Table joined with itself

4. JOIN Conditions vs Filters
ON: Specifies the condition used to match rows between tables.

WHERE: Filters the final result after the JOIN.

Example:
SELECT *
FROM students s
LEFT JOIN marks m
ON s.id = m.student_id
WHERE s.id > 1;


Here:
- ON matches students with marks.
- WHERE keeps only students whose ID is greater than 1.
Important interview point: A condition in WHERE can remove unmatched rows from a LEFT JOIN.

For example:
-- Keeps students without Maths marks too
SELECT *
FROM students s
LEFT JOIN marks m
ON s.id = m.student_id
AND m.subject = 'Maths';


Compare this with putting m.subject = 'Maths' in WHERE, which removes NULL-matched rows.
5. Understanding NULL
NULL represents a missing, unknown or unavailable value.

Important points:
1. NULL is not equal to zero.
2. NULL is not an empty string.
3. We cannot check NULL using = NULL.
4. Use IS NULL or IS NOT NULL.
Examples:
SELECT *
FROM students
WHERE marks IS NULL;


SELECT *
FROM students
WHERE marks IS NOT NULL;


NULL in calculations
Any normal arithmetic operation involving NULL generally returns NULL.

Example:
SELECT 100 + NULL;


Result: NULL.
Handling NULL using COALESCE
COALESCE() returns the first non-NULL value.

Syntax:
COALESCE(value1, value2, value3)


Example:
SELECT name,
       COALESCE(marks, 0) AS marks
FROM students;


If marks are NULL, zero is displayed instead.
6. NULL Behaviour in Aggregate Functions
Aggregate functions perform calculations on multiple rows.
Function	NULL behaviour
COUNT(*)	Counts all rows
COUNT(column)	Ignores NULL
SUM(column)	Ignores NULL
AVG(column)	Ignores NULL
MIN(column)	Ignores NULL
MAX(column)	Ignores NULL

Example:
SELECT COUNT(*), COUNT(marks), AVG(marks)
FROM students;


Remember: COUNT(*) counts rows, whereas COUNT(marks) counts only non-NULL marks.
7. Expressions and Aliases
Expression: A combination of columns, operators or functions used to calculate a value.

Example:
SELECT price,
       quantity,
       price * quantity AS total_amount
FROM orders;


Alias: A temporary name given to a column or table using AS.

Example:
SELECT name AS student_name
FROM students;


Table alias:
SELECT s.name, m.subject
FROM students AS s
JOIN marks AS m
ON s.id = m.student_id;


Aliases make SQL queries shorter and easier to understand.
8. Important Row Count Rules
Suppose:
- Students table has 4 rows.
- Marks table has 4 rows.
- Student 1 matches 2 marks rows.
- Student 3 matches 1 marks row.
- Student 2 and 4 have no matches.
- One marks row has no matching student.
JOIN	Number of rows
INNER JOIN	3
LEFT JOIN	5
RIGHT JOIN	4
FULL OUTER JOIN	6
CROSS JOIN	16

Important: JOIN row counts depend on the number of matching records, not just the number of rows in each table.
