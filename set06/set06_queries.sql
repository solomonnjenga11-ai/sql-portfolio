-- ============================================================
-- Set 06 — Window Functions & CTEs
-- Topics: WITH (CTEs), ROW_NUMBER() OVER (PARTITION BY), COALESCE, TOP N
-- Databases: LargeCo, SaleCo, Library
-- ============================================================


-- ---------------------------------------------------------------
-- -- For each Alabama customer, show their single largest invoice
-- Uses ROW_NUMBER() OVER (PARTITION BY) to rank per customer
-- COALESCE handles customers with no invoices (shows 0)
-- ---------------------------------------------------------------
WITH Ranked AS (
    SELECT
        C.cust_code,
        C.cust_fname,
        C.cust_lname,
        C.cust_street,
        C.cust_city,
        C.cust_state,
        C.cust_zip,
        I.inv_date,
        I.inv_total,
        ROW_NUMBER() OVER (
            PARTITION BY C.cust_code
            ORDER BY I.inv_total DESC
        ) AS rn
    FROM dbo.lgcustomer AS C
    LEFT JOIN dbo.lginvoice AS I
        ON I.cust_code = C.cust_code
    WHERE C.cust_state = 'AL'
)
SELECT
    cust_code,
    cust_fname,
    cust_lname,
    cust_street,
    cust_city,
    cust_state,
    cust_zip,
    inv_date,
    COALESCE(inv_total, 0) AS Largest_Invoice
FROM Ranked
WHERE rn = 1
ORDER BY cust_lname, cust_fname;


-- ---------------------------------------------------------------
-- -- Top 2 employees by units sold of BINDER PRIME brand
-- in the Nov 1 – Dec 5 2017 window, sorted by last name
-- ---------------------------------------------------------------
SELECT *
FROM (
    SELECT TOP 2
        A.emp_num,
        A.emp_fname,
        A.emp_lname,
        A.emp_email,
        SUM(C.line_qty) AS Total_Units_Sold
    FROM dbo.lgemployee AS A
    JOIN dbo.lginvoice  AS B ON B.employee_id = A.emp_num
    JOIN dbo.lgline     AS C ON C.inv_num     = B.inv_num
    JOIN dbo.lgproduct  AS D ON D.prod_sku    = C.prod_sku
    JOIN dbo.lgbrand    AS E ON E.brand_id    = D.brand_id
    WHERE E.brand_name = 'BINDER PRIME'
      AND B.inv_date BETWEEN '2017-11-01' AND '2017-12-05'
    GROUP BY A.emp_num, A.emp_fname, A.emp_lname, A.emp_email
    ORDER BY Total_Units_Sold DESC
) AS X
ORDER BY emp_lname;


-- ---------------------------------------------------------------
-- -- Brand with the single highest average product price
-- ---------------------------------------------------------------
SELECT TOP 1
    A.brand_id,
    A.brand_name,
    A.brand_type,
    CAST(AVG(B.prod_price) AS DECIMAL(10,2)) AS highest_Avg_Price
FROM dbo.lgbrand AS A
JOIN dbo.lgproduct AS B ON B.brand_id = A.brand_id
GROUP BY A.brand_id, A.brand_name, A.brand_type
ORDER BY AVG(B.prod_price) DESC;


-- ---------------------------------------------------------------
-- -- Cloud books with author info + how many total books each author has written
-- ---------------------------------------------------------------
SELECT
    A.BOOK_NUM,
    A.BOOK_TITLE,
    A.BOOK_SUBJECT,
    C.AU_LNAME,
    X.Number_of_Books
FROM dbo.BOOK AS A
JOIN dbo.WRITES AS B ON B.BOOK_NUM = A.BOOK_NUM
JOIN dbo.AUTHOR AS C ON C.AU_ID    = B.AU_ID
JOIN (
    SELECT AU_ID, COUNT(DISTINCT BOOK_NUM) AS Number_of_Books
    FROM dbo.WRITES
    GROUP BY AU_ID
) AS X ON X.AU_ID = C.AU_ID
WHERE A.BOOK_SUBJECT = 'Cloud'
ORDER BY A.BOOK_TITLE, C.AU_LNAME;


-- ---------------------------------------------------------------
-- (SaleCo)
-- Summary stats across all customers:
-- total invoices, total sales, min/max/avg customer purchase totals
-- ---------------------------------------------------------------
WITH CustomerTotals AS (
    SELECT
        I.CUS_CODE,
        COUNT(DISTINCT I.INV_NUMBER)          AS Num_Invoices,
        SUM(L.LINE_UNITS * L.LINE_PRICE)      AS Total_Customer_Purchases
    FROM INVOICE I
    JOIN LINE L ON I.INV_NUMBER = L.INV_NUMBER
    GROUP BY I.CUS_CODE
)
SELECT
    SUM(Num_Invoices)                                           AS Total_Invoices,
    CAST(SUM(Total_Customer_Purchases)  AS DECIMAL(10,2))       AS Total_Sales,
    CAST(MIN(Total_Customer_Purchases)  AS DECIMAL(10,2))       AS Minimum_Customer_Purchases,
    CAST(MAX(Total_Customer_Purchases)  AS DECIMAL(10,2))       AS Largest_Customer_Purchases,
    CAST(AVG(Total_Customer_Purchases)  AS DECIMAL(10,2))       AS Average_Customer_Purchases
FROM CustomerTotals;


-- ---------------------------------------------------------------
-- Query (Custom)
-- Most expensive Cloud book per author; ties included
-- Uses MAX() OVER (PARTITION BY) window function
-- ---------------------------------------------------------------
WITH CloudBooks AS (
    SELECT
        A.AU_ID,
        A.AU_FNAME,
        A.AU_LNAME,
        B.BOOK_NUM,
        B.BOOK_TITLE,
        B.BOOK_COST,
        MAX(B.BOOK_COST) OVER (PARTITION BY A.AU_ID) AS MaxCostPerAuthor
    FROM AUTHOR A
    JOIN WRITES W ON A.AU_ID    = W.AU_ID
    JOIN BOOK   B ON W.BOOK_NUM = B.BOOK_NUM
    WHERE B.BOOK_SUBJECT = 'Cloud'
)
SELECT AU_ID, AU_FNAME, AU_LNAME, BOOK_NUM, BOOK_TITLE, BOOK_COST
FROM CloudBooks
WHERE BOOK_COST = MaxCostPerAuthor
ORDER BY AU_LNAME, AU_FNAME, BOOK_TITLE;
