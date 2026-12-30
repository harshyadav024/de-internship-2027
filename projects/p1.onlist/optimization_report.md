# PostgreSQL Query Optimisation Report

## Project: Olist Data Warehouse

### Objective
To understand and demonstrate PostgreSQL query optimisation using execution plans, indexes, query rewriting and pre-aggregation.

### Benchmark Dataset
- Original fact table: `dw.fact_order_items`
- Benchmark table: `dw.fact_order_items_bench`
- Approximate benchmark rows: 2,027,700

---

## Experiment 1: Avoiding Functions on Indexed Columns

**Problem:** Applying a cast/function to an indexed column can prevent efficient index usage.

**Before query:**
```sql
SELECT SUM(price)
FROM dw.fact_order_items_bench
WHERE order_date_key::TEXT LIKE '2017%';
```

**Optimisation:** Rewrote the condition using a date-key range.

**Before execution time:** ___ ms

**After execution time:** ___ ms

**Before plan node:** ___

**After plan node:** ___

**Observation:** ___

---

## Experiment 2: Composite Index

**Problem:** Filtering using seller_key and order_date_key.

**Optimisation:** Created a composite index on both columns.

**Before execution time:** ___ ms

**After execution time:** ___ ms

**Before plan node:** ___

**After plan node:** ___

**Observation:** ___

---

## Experiment 3: Partial Index

**Problem:** Filtering expensive order items.

**Optimisation:** Created an index containing only records where price > 500.

**Before execution time:** ___ ms

**After execution time:** ___ ms

**Before plan node:** ___

**After plan node:** ___

**Observation:** ___

---

## Experiment 4: Pre-aggregation

**Problem:** Repeatedly calculating seller revenue by date from the large fact table.

**Optimisation:** Created a materialized view containing pre-aggregated revenue.

**Before execution time:** ___ ms

**After execution time:** ___ ms

**Before plan node:** ___

**After plan node:** ___

**Observation:** ___

---

## Experiment 5: Index-only Scan

**Problem:** Retrieving seller_key and price for aggregation.

**Optimisation:** Created an index on seller_key with price included.

**Before execution time:** ___ ms

**After execution time:** ___ ms

**Before plan node:** ___

**After plan node:** ___

**Observation:** ___

---

## Final Summary

- Number of experiments: 5
- Number of measurable improvements: ___
- Biggest improvement: ___
- Most useful optimisation technique: ___

### Key Learning

Query optimisation is not simply about adding indexes. It involves understanding execution plans, reducing unnecessary scans, choosing suitable indexes and avoiding repeated calculations.
