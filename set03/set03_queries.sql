-- ============================================================
-- Set 03 — Joins & Expressions
-- Topics: Multi-table JOIN, computed columns, CASE WHEN, LIKE, CONVERT
-- Databases: SaleCo, LargeCo
-- ============================================================


-- ---------------------------------------------------------------
-- -- Invoice total per line item (units * price) per customer
-- ---------------------------------------------------------------
SELECT
    B.[CUS_CODE],
    B.[INV_NUMBER],
    CAST(A.[LINE_UNITS] * A.[LINE_PRICE] AS DECIMAL(10,2)) AS [Invoice Total]
FROM dbo.[INVOICE] AS B
JOIN dbo.[LINE] AS A
    ON B.[INV_NUMBER] = A.[INV_NUMBER]
ORDER BY B.[CUS_CODE], B.[INV_NUMBER];


-- ---------------------------------------------------------------
-- -- Number of invoices and total purchases per customer
-- ---------------------------------------------------------------
SELECT
    B.[CUS_CODE],
    COUNT(B.[INV_NUMBER]) AS [Number of Invoice],
    CAST(SUM(A.[LINE_UNITS] * A.[LINE_PRICE]) AS DECIMAL(10,2)) AS [Total Customer Purchases]
FROM dbo.[INVOICE] AS B
JOIN dbo.[LINE] AS A
    ON B.[INV_NUMBER] = A.[INV_NUMBER]
GROUP BY B.[CUS_CODE];


-- ---------------------------------------------------------------
-- -- Customers (code + balance) who made at least one purchase
-- ---------------------------------------------------------------
SELECT DISTINCT B.[CUS_CODE], B.[CUS_BALANCE]
FROM dbo.[CUSTOMER] AS B
JOIN dbo.[INVOICE] AS C
    ON C.[CUS_CODE] = B.[CUS_CODE]
JOIN dbo.[LINE] AS D
    ON D.[INV_NUMBER] = C.[INV_NUMBER]
WHERE [LINE_UNITS] * [LINE_PRICE] > 0
ORDER BY B.[CUS_CODE];


-- ---------------------------------------------------------------
-- -- Min, max, and average balance of customers who made purchases
-- ---------------------------------------------------------------
SELECT
    MIN([CUS_BALANCE])                                   AS [Minimum Balance],
    MAX([CUS_BALANCE])                                   AS [Maximum Balance],
    CAST(AVG([CUS_BALANCE]) AS DECIMAL(10,2))            AS [Average Balance]
FROM (
    SELECT DISTINCT B.[CUS_CODE], B.[CUS_BALANCE]
    FROM dbo.[CUSTOMER] AS B
    JOIN dbo.[INVOICE] AS C ON C.[CUS_CODE] = B.[CUS_CODE]
    JOIN dbo.[LINE]    AS D ON D.[INV_NUMBER] = C.[INV_NUMBER]
    WHERE [LINE_UNITS] * [LINE_PRICE] > 0
) AS X;


-- ---------------------------------------------------------------
-- -- Salary history for three specific employees
-- Displays empty string instead of NULL for sal_end
-- ---------------------------------------------------------------
SELECT
    A.[emp_num],
    A.[emp_lname],
    A.[emp_fname],
    B.[sal_from],
    CASE WHEN B.[sal_end] IS NULL
         THEN ''
         ELSE CONVERT(VARCHAR(10), B.[sal_end], 101)
    END AS sal_end,
    B.[sal_amount]
FROM dbo.[lgemployee] AS A
JOIN dbo.[lgsalary_history] AS B
    ON B.[emp_num] = A.[emp_num]
WHERE A.[emp_num] IN (83731, 83745, 84039)
ORDER BY A.[emp_num], B.[sal_from];


-- ---------------------------------------------------------------
-- (Version A — Employee title filter)
-- Employees whose title ends in 'associate', with department
-- ---------------------------------------------------------------
SELECT
    E.emp_num,
    E.emp_lname,
    E.emp_email,
    E.emp_title,
    D.dept_name
FROM dbo.lgemployee AS E
JOIN dbo.lgdepartment AS D
    ON E.dept_num = D.dept_num
WHERE E.emp_title LIKE '%associate'
ORDER BY D.dept_name, E.emp_title;


-- ---------------------------------------------------------------
-- (Version B — Foresters Best brand customers in 2017)
-- ---------------------------------------------------------------
SELECT DISTINCT
    C.cust_fname, C.cust_lname,
    C.cust_street, C.cust_city, C.cust_state, C.cust_zip
FROM lgcustomer AS C
JOIN lginvoice   AS I ON C.cust_code = I.cust_code
JOIN lgline      AS L ON I.inv_num    = L.inv_num
JOIN lgproduct   AS P ON L.prod_sku   = P.prod_sku
JOIN lgbrand     AS B ON P.brand_id   = B.brand_id
WHERE B.brand_name = 'Foresters Best'
  AND I.inv_date BETWEEN '2017-01-01' AND '2017-12-31'
ORDER BY C.cust_state, C.cust_lname, C.cust_fname;


-- ---------------------------------------------------------------
-- -- Number of products per brand
-- ---------------------------------------------------------------
SELECT
    A.[brand_name],
    COUNT([prod_sku]) AS [Number of Products]
FROM dbo.[lgbrand] AS A
JOIN dbo.[lgproduct] AS B
    ON B.[brand_id] = A.[brand_id]
GROUP BY A.[brand_name]
ORDER BY A.[brand_name];
