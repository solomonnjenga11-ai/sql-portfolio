-- ============================================================
-- Comprehensive Exam — Advanced SQL
-- Topics: All of the above combined
-- Databases: LargeCo, SaleCo, Library, OnlineSalesCo
-- ============================================================


-- -- Current salaries of employees in department 300 (sal_end IS NULL), sorted highest first
SELECT
    C.[emp_num],
    C.[emp_lname],
    C.[emp_fname],
    CAST(A.[sal_amount] AS DECIMAL(10,0)) AS Sal_Amount
FROM dbo.[lgemployee]    AS C
JOIN dbo.[lgdepartment]  AS B ON B.[dept_num] = C.[dept_num]
JOIN dbo.[lgsalary_history] AS A ON A.[emp_num] = C.[emp_num]
WHERE B.[dept_num] = 300
  AND A.[sal_end] IS NULL
ORDER BY A.[sal_amount] DESC;


-- -- Total invoice amounts per employee (only employees with invoices > $0)
SELECT
    A.[emp_num],
    A.[emp_lname],
    A.[emp_fname],
    SUM(B.[inv_total]) AS [Total Invoices]
FROM dbo.[lgemployee] AS A
JOIN dbo.[lginvoice]  AS B ON B.[employee_id] = A.[emp_num]
GROUP BY A.[emp_num], A.[emp_lname], A.[emp_fname]
HAVING SUM(B.[inv_total]) > 0
ORDER BY A.[emp_lname], A.[emp_fname];


-- -- Number of books written per author, sorted by count descending then AU_ID
SELECT
    A.[AU_ID],
    COUNT(C.[BOOK_NUM]) AS [Books Written]
FROM dbo.[AUTHOR] A
JOIN dbo.[WRITES] AS B ON B.[AU_ID]    = A.[AU_ID]
JOIN dbo.[BOOK]   AS C ON C.[BOOK_NUM] = B.[BOOK_NUM]
GROUP BY A.[AU_ID]
ORDER BY COUNT(C.[BOOK_NUM]) DESC, A.[AU_ID] ASC;


-- -- Author last name, first name, and book number — all pairings
SELECT
    A.[AU_LNAME],
    A.[AU_FNAME],
    C.[BOOK_NUM]
FROM dbo.[AUTHOR] AS A
JOIN dbo.[WRITES] AS B ON B.[AU_ID]    = A.[AU_ID]
JOIN dbo.[BOOK]   AS C ON C.[BOOK_NUM] = B.[BOOK_NUM]
ORDER BY A.[AU_LNAME], A.[AU_FNAME], C.[BOOK_NUM];


-- -- Author ID, book number, title, and subject — sorted by book then author
SELECT
    A.[AU_ID],
    C.[BOOK_NUM],
    C.[BOOK_TITLE],
    C.[BOOK_SUBJECT]
FROM dbo.[AUTHOR] AS A
JOIN dbo.[WRITES] AS B ON B.[AU_ID]    = A.[AU_ID]
JOIN dbo.[BOOK]   AS C ON C.[BOOK_NUM] = B.[BOOK_NUM]
ORDER BY C.[BOOK_NUM], A.[AU_ID];


-- -- Number of products supplied by each vendor broken down by brand
SELECT
    A.[vend_id],
    A.[vend_name],
    D.[brand_name],
    COUNT(C.[prod_sku]) AS NUMPRODUCTS
FROM dbo.[lgvendor]   AS A
JOIN dbo.[lgsupplies] AS B ON B.[vend_id]  = A.[vend_id]
JOIN dbo.[lgproduct]  AS C ON C.[prod_sku] = B.[prod_sku]
JOIN dbo.[lgbrand]    AS D ON D.[brand_id] = C.[brand_id]
GROUP BY A.[vend_id], A.[vend_name], [brand_name]
ORDER BY A.[vend_name], D.[brand_name];


-- -- Currently checked-out books (no check-in date) with author and patron info
SELECT
    A.[BOOK_NUM],
    A.[BOOK_TITLE],
    C.[AU_LNAME],
    C.[AU_FNAME],
    E.[PAT_ID],
    E.[PAT_LNAME],
    E.[PAT_TYPE]
FROM dbo.[BOOK]     AS A
JOIN dbo.[WRITES]   AS B ON B.[BOOK_NUM] = A.[BOOK_NUM]
JOIN dbo.[AUTHOR]   AS C ON C.[AU_ID]    = B.[AU_ID]
JOIN dbo.[CHECKOUT] AS D ON D.[BOOK_NUM] = A.[BOOK_NUM]
JOIN dbo.[PATRON]   AS E ON E.[PAT_ID]   = D.[PAT_ID]
WHERE D.[CHECK_IN_DATE] IS NULL
ORDER BY A.[BOOK_TITLE];


-- -- Each book's total checkout count (including never-checked-out books via LEFT JOIN)
SELECT
    A.[BOOK_NUM],
    A.[BOOK_TITLE],
    COUNT(B.[BOOK_NUM]) AS [Times Checked Out]
FROM dbo.[BOOK] AS A
LEFT JOIN dbo.[CHECKOUT] AS B ON B.[BOOK_NUM] = A.[BOOK_NUM]
GROUP BY A.[BOOK_NUM], A.[BOOK_TITLE]
ORDER BY COUNT(B.[BOOK_NUM]) DESC, A.[BOOK_TITLE];


-- -- 5-table join: Invoice → Customer → Employee → Department → Manager
-- Filter for customer 'Hagan' on invoice date 2017-05-18
SELECT
    M.emp_fname    AS Manager_FName,
    M.emp_lname    AS Manager_LName,
    D.dept_name,
    D.dept_phone,
    E.emp_fname    AS Employee_FName,
    E.emp_lname    AS Employee_LName,
    C.cust_fname   AS Customer_FName,
    C.cust_lname   AS Customer_LName,
    I.inv_date,
    I.inv_total
FROM dbo.lginvoice    AS I
JOIN dbo.lgcustomer   AS C ON C.cust_code = I.cust_code
JOIN dbo.lgemployee   AS E ON E.emp_num   = I.employee_id
JOIN dbo.lgdepartment AS D ON D.dept_num  = E.dept_num
JOIN dbo.lgemployee   AS M ON M.emp_num   = D.emp_num  -- self-join for manager
WHERE C.cust_lname = 'Hagan'
  AND I.inv_date   = '2017-05-18'
ORDER BY M.emp_lname, M.emp_fname;


-- -- Balance stats for ONLINE SalesCo customers who HAVE placed orders
SELECT
    MIN([CUS_BALANCE])                            AS [minimum balance],
    MAX([CUS_BALANCE])                            AS [maximum balance],
    CAST(AVG([CUS_BALANCE]) AS DECIMAL(10,2))     AS [average balance]
FROM (
    SELECT DISTINCT A.[CUS_CODE], A.[CUS_BALANCE]
    FROM dbo.[Customer] AS A
    JOIN dbo.[Invoice]  AS B ON B.[CUS_CODE] = A.[CUS_CODE]
) AS X;


-- -- All patrons with full name concatenated, sorted case-insensitively by type → last → first
SELECT
    [PAT_ID],
    [PAT_FNAME] + ' ' + [PAT_LNAME] AS full_name,
    [PAT_TYPE]
FROM dbo.[PATRON]
ORDER BY LOWER([PAT_TYPE]), LOWER([PAT_LNAME]), LOWER([PAT_FNAME]);
