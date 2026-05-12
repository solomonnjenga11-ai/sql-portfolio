# SQL Portfolio — Data Management & Modeling

**Language:** T-SQL (Microsoft SQL Server)  
**Level:** Graduate — MS Business Analytics  

---

## Overview

This repository showcases SQL query-writing skills across a range of complexity levels, from basic filtering and aggregation through advanced window functions and database design. Three relational datasets are used throughout:

- **LargeCo** — A paint/hardware supply company with customers, employees, products, brands, vendors, invoices, and salary history.
- **SaleCo** — A retail company with customers, invoices, and line items.
- **Library** — A library system with authors, books, patrons, and checkout records.

Each folder contains a `.sql` file with fully commented queries and a `screenshots/` folder showing the actual output from SQL Server Management Studio.

---

## Repository Structure

```
sql-portfolio/
├── set01/   — Basic SELECT, WHERE, COUNT, date filtering, GROUP BY
├── set02/   — GROUP BY, HAVING, aggregate functions, NULL handling
├── set03/   — Multi-table JOINs, computed columns, CASE expressions
├── set04/   — Subqueries, derived tables, aggregation across joins
├── set05/   — Correlated subqueries, IN / NOT IN, set-intersection logic
├── set06/   — Window functions (ROW_NUMBER, OVER/PARTITION BY), CTEs
├── set07/   — DDL & DML: CREATE TABLE, ALTER TABLE, INSERT, UPDATE
├── exam/    — Comprehensive exam covering all of the above
└── README.md
```

---

## Concepts Covered

| Set | Key Concepts |
|-----|-------------|
| 01 | `SELECT`, `WHERE`, `COUNT`, `BETWEEN`, date filtering, `GROUP BY`, `ORDER BY` |
| 02 | `HAVING`, aggregate functions (`MIN`, `MAX`, `AVG`, `SUM`), `DISTINCT`, `NULL` checks |
| 03 | Multi-table `JOIN`, computed columns, `CASE WHEN`, `LIKE`, `CONVERT` |
| 04 | Derived table subqueries, `FORMAT()`, `CAST()`, aggregation across joins |
| 05 | Correlated subqueries, `IN` / `NOT IN`, set-intersection logic |
| 06 | `WITH` (CTEs), `ROW_NUMBER() OVER (PARTITION BY ...)`, `COALESCE`, `TOP N` |
| 07 | `CREATE TABLE`, `ALTER TABLE ADD`, `INSERT INTO`, `UPDATE`, `DROP TABLE IF EXISTS`, foreign keys |

---

## Sample Highlights

**Ranking invoices per customer using a window function:**
```sql
WITH Ranked AS (
    SELECT
        c.cust_code, c.cust_fname, c.cust_lname,
        i.inv_date, i.inv_total,
        ROW_NUMBER() OVER (
            PARTITION BY c.cust_code
            ORDER BY i.inv_total DESC
        ) AS rn
    FROM lgcustomer AS c
    LEFT JOIN lginvoice AS i ON i.cust_code = c.cust_code
    WHERE c.cust_state = 'AL'
)
SELECT * FROM Ranked WHERE rn = 1
ORDER BY cust_lname, cust_fname;
```

**Set-intersection: customers who purchased two specific products:**
```sql
SELECT c.cus_code, c.cus_fname, c.cus_lname
FROM saleco_customer AS c
WHERE c.cus_code IN (
    SELECT b.cus_code FROM saleco_invoice AS b
    JOIN saleco_line AS l ON b.inv_number = l.inv_number
    WHERE l.p_code = '13-Q2/P2'
)
AND c.cus_code IN (
    SELECT b.cus_code FROM saleco_invoice AS b
    JOIN saleco_line AS l ON b.inv_number = l.inv_number
    WHERE l.p_code = '23109-HB'
)
ORDER BY c.cus_lname, c.cus_fname;
```

**Most expensive book per author with ties (window function):**
```sql
WITH RankedBooks AS (
    SELECT
        a.AU_ID, a.AU_FNAME, a.AU_LNAME,
        b.BOOK_NUM, b.BOOK_TITLE, b.BOOK_COST,
        MAX(b.BOOK_COST) OVER (PARTITION BY a.AU_ID) AS MaxCostPerAuthor
    FROM author AS a
    JOIN writes AS w ON a.AU_ID = w.AU_ID
    JOIN book   AS b ON w.BOOK_NUM = b.BOOK_NUM
    WHERE b.BOOK_SUBJECT = 'Cloud'
)
SELECT AU_ID, AU_FNAME, AU_LNAME, BOOK_NUM, BOOK_TITLE, BOOK_COST
FROM RankedBooks
WHERE BOOK_COST = MaxCostPerAuthor
ORDER BY AU_LNAME, AU_FNAME, BOOK_TITLE;
```

---

## How to Run

1. Connect to a Microsoft SQL Server instance.
2. Load the relevant database (LargeCo, SaleCo, or Library schema).
3. Open any `.sql` file and execute against the appropriate database context.
4. Refer to the `screenshots/` folder in each set for expected output.

---

*SQL query portfolio demonstrating progressive skill development from basic retrieval through advanced analytical queries and database design.*
