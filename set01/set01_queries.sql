-- ============================================================
-- Set 01 — Basic Queries
-- Topics: SELECT, WHERE, COUNT, date filtering, GROUP BY, ORDER BY
-- Databases: ConstructCo, SaleCo
-- ============================================================


-- ---------------------------------------------------------------
-- -- Validate ASSIGN_CHARGE by comparing it to CHG_HR * HOURS
-- ---------------------------------------------------------------
SELECT
    [ASSIGN_NUM],
    [EMP_NUM],
    [PROJ_NUM],
    [ASSIGN_CHARGE],
    [ASSIGN_CHG_HR] * [ASSIGN_HOURS] AS Validate_ASSIGN_CHARGE
FROM dbo.[ASSIGNMENT]
ORDER BY [ASSIGN_NUM];


-- ---------------------------------------------------------------
-- -- Count customers with a balance greater than 500
-- ---------------------------------------------------------------
SELECT COUNT(*) AS [CUS_BALANCE]
FROM dbo.[CUSTOMER]
WHERE [CUS_BALANCE] > 500;


-- ---------------------------------------------------------------
-- Query
-- Count all invoices generated in January 2018
-- ---------------------------------------------------------------
SELECT COUNT(*) AS January_Invoice_Count
FROM dbo.[INVOICE]
WHERE [INV_DATE] >= '2018-01-01'
  AND [INV_DATE] < '2018-02-01';


-- ---------------------------------------------------------------
-- Query
-- List customers (code, last name, first name) with initial 'G'
-- ---------------------------------------------------------------
SELECT [CUS_CODE], [CUS_LNAME], [CUS_FNAME]
FROM dbo.[CUSTOMER]
WHERE [CUS_INITIAL] = 'G';


-- ---------------------------------------------------------------
-- Query
-- Find customers with balance between 100 and 500 (exclusive)
-- Sort by customer balance
-- ---------------------------------------------------------------
SELECT *
FROM dbo.[CUSTOMER]
WHERE [CUS_BALANCE] > 100
  AND [CUS_BALANCE] < 500
ORDER BY [CUS_BALANCE];


-- ---------------------------------------------------------------
-- -- Sum of assignment hours and charges grouped by project
-- ---------------------------------------------------------------
SELECT
    [PROJ_NUM],
    SUM([ASSIGN_HOURS])  AS SumOfASSIGN_HRS,
    SUM([ASSIGN_CHARGE]) AS SumOfASSIGN_CHARGE
FROM dbo.[ASSIGNMENT]
GROUP BY [PROJ_NUM]
ORDER BY [PROJ_NUM];


-- ---------------------------------------------------------------
-- -- Count total number of invoices in SaleCo
-- ---------------------------------------------------------------
SELECT COUNT([INV_NUMBER]) AS Total_No_Invoice
FROM dbo.[INVOICE];
