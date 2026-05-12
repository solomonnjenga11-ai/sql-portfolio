-- ============================================================
-- Set 05 — Advanced Subqueries
-- Topics: Correlated subqueries, IN / NOT IN, set-intersection logic
-- Databases: LargeCo, SaleCo, Library
-- ============================================================


-- ---------------------------------------------------------------
-- -- Customers served by BOTH employee 83649 AND employee 83677
-- (Set-intersection via double IN subquery)
-- ---------------------------------------------------------------
SELECT c.cust_code, c.cust_fname, c.cust_lname
FROM dbo.lgcustomer AS c
WHERE c.cust_code IN (
    SELECT cust_code FROM dbo.lginvoice
    WHERE employee_id = 83649
)
AND c.cust_code IN (
    SELECT cust_code FROM dbo.lginvoice
    WHERE employee_id = 83677
)
ORDER BY c.cust_lname, c.cust_fname;


-- ---------------------------------------------------------------
-- -- Brand name, type, average price, and total units sold
-- ---------------------------------------------------------------
SELECT
    b.brand_name,
    b.brand_type,
    FORMAT(p.avg_price, 'N2') AS avg_price,
    s.total_units_sold
FROM dbo.lgbrand AS b
JOIN (
    SELECT brand_id, AVG(prod_price) AS avg_price
    FROM dbo.lgproduct
    GROUP BY brand_id
) AS p ON b.brand_id = p.brand_id
JOIN (
    SELECT pr.brand_id, SUM(l.line_qty) AS total_units_sold
    FROM dbo.lgproduct AS pr
    JOIN dbo.lgline AS l ON pr.prod_sku = l.prod_sku
    GROUP BY pr.brand_id
) AS s ON b.brand_id = s.brand_id
ORDER BY b.brand_name;


-- ---------------------------------------------------------------
-- Query
-- SaleCo customers who purchased BOTH products 13-Q2/P2 AND 23109-HB
-- ---------------------------------------------------------------
SELECT c.cus_code, c.cus_fname, c.cus_lname
FROM dbo.customer AS c
WHERE c.cus_code IN (
    SELECT b.cus_code FROM dbo.invoice AS b
    JOIN dbo.line AS l ON b.inv_number = l.inv_number
    WHERE l.p_code = '13-Q2/P2'
)
AND c.cus_code IN (
    SELECT b.cus_code FROM dbo.invoice AS b
    JOIN dbo.line AS l ON b.inv_number = l.inv_number
    WHERE l.p_code = '23109-HB'
)
ORDER BY c.cus_lname, c.cus_fname;


-- ---------------------------------------------------------------
-- Query
-- Product with the highest inventory value (qty * price), with vendor
-- ---------------------------------------------------------------
SELECT TOP 1
    p.p_code,
    p.p_descript,
    p.p_qoh,
    p.p_price,
    (p.p_qoh * p.p_price) AS inventory_value,
    v.v_name
FROM dbo.product AS p
JOIN dbo.vendor AS v ON p.v_code = v.v_code
ORDER BY inventory_value DESC;


-- ---------------------------------------------------------------
-- Query
-- Product(s) more expensive than all products from non-Florida vendors
-- ---------------------------------------------------------------
SELECT p.p_code, p.p_descript, p.p_price, v.v_name
FROM dbo.product AS p
JOIN dbo.vendor AS v ON p.v_code = v.v_code
WHERE v.v_state <> 'FL'
  AND p.p_price = (
      SELECT MAX(p2.p_price)
      FROM dbo.product AS p2
      JOIN dbo.vendor AS v2 ON p2.v_code = v2.v_code
      WHERE v2.v_state <> 'FL'
  );


-- ---------------------------------------------------------------
-- -- Authors who have NOT written any Programming books (using NOT IN + JOIN)
-- ---------------------------------------------------------------
SELECT a.AU_ID, a.AU_FNAME, a.AU_LNAME
FROM dbo.AUTHOR AS a
WHERE a.AU_ID NOT IN (
    SELECT w.AU_ID
    FROM dbo.WRITES AS w
    JOIN dbo.BOOK AS b ON w.BOOK_NUM = b.BOOK_NUM
    WHERE b.BOOK_SUBJECT = 'Programming'
)
ORDER BY a.AU_LNAME;
