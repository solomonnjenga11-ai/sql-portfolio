-- ============================================================
-- Set 04 — Subqueries & Derived Tables
-- Topics: Derived table subqueries, FORMAT, CAST, aggregation across joins
-- Databases: LargeCo, SaleCo, Library
-- ============================================================


-- ---------------------------------------------------------------
-- -- Least (minimum) average product price across all brands
-- ---------------------------------------------------------------
SELECT FORMAT(MIN(avgprice), 'N2') AS leastaverageprice
FROM (
    SELECT brand_id, AVG(prod_price) AS avgprice
    FROM lgproduct
    GROUP BY brand_id
) AS brandaverages;


-- ---------------------------------------------------------------
-- -- Minimum customer balance in LargeCo customer table
-- ---------------------------------------------------------------
SELECT FORMAT(MIN(cust_balance), 'N2') AS leastcustomerbalance
FROM lgcustomer;


-- ---------------------------------------------------------------
-- -- Books checked out more than 5 times, sorted by frequency
-- ---------------------------------------------------------------
SELECT
    b.book_num,
    b.book_title,
    x.times_checked_out
FROM book b
JOIN (
    SELECT book_num, COUNT(book_num) AS times_checked_out
    FROM checkout
    GROUP BY book_num
    HAVING COUNT(book_num) > 5
) AS x ON b.book_num = x.book_num
ORDER BY x.times_checked_out DESC, b.book_title;


-- ---------------------------------------------------------------
-- -- Each employee's salary at their oldest (first) salary record
-- ---------------------------------------------------------------
SELECT
    e.emp_num,
    e.emp_lname,
    e.emp_fname,
    CAST(s.sal_amount AS INT) AS sal_amount
FROM lgemployee e
JOIN lgsalary_history s
    ON e.emp_num = s.emp_num
JOIN (
    SELECT emp_num, MIN(sal_from) AS oldest_from
    FROM lgsalary_history
    GROUP BY emp_num
) x ON s.emp_num = x.emp_num AND s.sal_from = x.oldest_from
ORDER BY e.emp_num;


-- ---------------------------------------------------------------
-- -- Balance stats for SaleCo customers who have NO invoices
-- ---------------------------------------------------------------
SELECT
    CAST(ROUND(SUM(c.cus_balance),  2) AS DECIMAL(10,2)) AS total_balance,
    CAST(ROUND(MIN(c.cus_balance),  2) AS DECIMAL(10,2)) AS minimum_balance,
    CAST(ROUND(MAX(c.cus_balance),  2) AS DECIMAL(10,2)) AS maximum_balance,
    CAST(ROUND(AVG(c.cus_balance),  2) AS DECIMAL(10,2)) AS average_balance
FROM dbo.customer c
WHERE c.cus_code NOT IN (
    SELECT DISTINCT i.cus_code
    FROM dbo.invoice i
);


-- ---------------------------------------------------------------
-- (subquery only)
-- Authors who have NOT written any Programming books
-- ---------------------------------------------------------------
SELECT au_id, au_fname, au_lname
FROM author
WHERE au_id NOT IN (
    SELECT w.au_id
    FROM writes w
    JOIN book b ON w.book_num = b.book_num
    WHERE b.book_subject = 'Programming'
)
ORDER BY au_lname;
