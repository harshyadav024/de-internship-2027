Lesson 13---->
  
Inserting new data===>


  
Insert statement with values for all columns
  
INSERT INTO mytable
VALUES (value_or_expr, another_value_or_expr, …),
       (value_or_expr_2, another_value_or_expr_2, …),
       …;

Insert statement with specific columns

INSERT INTO mytable
(column, another_column, …)
VALUES (value_or_expr, another_value_or_expr, …),
      (value_or_expr_2, another_value_or_expr_2, …),
      …;



Lesson 14---->

Updating rows


Update statement with values

UPDATE mytable
SET column = value_or_expr, 
    other_column = another_value_or_expr, 
    …
WHERE condition;



Lesson 15---->

Deleting rows


Delete statement with condition

DELETE FROM mytable
WHERE condition;



Lesson 16---->

Creating tables

CREATE TABLE IF NOT EXISTS mytable (
    column DataType TableConstraint DEFAULT default_value,
    another_column DataType TableConstraint DEFAULT default_value,
    …
);



Lesson 17---->

Altering tables

Altering table to add new column(s)

ALTER TABLE mytable
ADD column DataType OptionalTableConstraint 
    DEFAULT default_value;



Altering table to remove column(s)
  
ALTER TABLE mytable
DROP column_to_be_deleted;



Altering table name
  
ALTER TABLE mytable
RENAME TO new_table_name;



Lesson 18---->

Dropping tables

DROP TABLE IF EXISTS mytable;




Subqueries====>

Lets say your company has a list of all Sales Associates, with data on the revenue that each Associate brings in, and their individual salary. Times are tight, and you now want to find out which of your Associates are costing the company more than the average revenue brought per Associate.

First, you would need to calculate the average revenue all the Associates are generating:

SELECT AVG(revenue_generated)
FROM sales_associates;

And then using that result, we can then compare the costs of each of the Associates against that value. To use it as a subquery, we can just write it straight into the WHERE clause of the query:

SELECT *
FROM sales_associates
WHERE salary > 
   (SELECT AVG(revenue_generated)
    FROM sales_associates);

As the constraint is executed, each Associate's salary will be tested against the value queried from the inner subquery.
