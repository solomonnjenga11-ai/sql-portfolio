-- ============================================================
-- Set 02 — Aggregation & Filtering
-- Topics: GROUP BY, HAVING, MIN/MAX/AVG/SUM, DISTINCT, NULL handling
-- Databases: LargeCo, SaleCo, Library
-- ============================================================


-- ---------------------------------------------------------------
-- -- Authors who have a known birth year
-- ---------------------------------------------------------------
SELECT [AU_ID], [AU_FNAME], [AU_LNAME]
FROM dbo.[AUTHOR]
WHERE [AU_BIRTHYEAR] IS NOT NULL
ORDER BY [AU_ID];


-- ---------------------------------------------------------------
-- -- Books with "database" anywhere in the title
-- ---------------------------------------------------------------
SELECT [BOOK_NUM], [BOOK_TITLE], [BOOK_SUBJECT]
FROM dbo.[BOOK]
WHERE [BOOK_TITLE] LIKE '%database%'
ORDER BY [BOOK_NUM];


-- ---------------------------------------------------------------
-- -- All patrons — full name concatenated, sorted case-insensitively
-- ---------------------------------------------------------------
SELECT
    [PAT_ID],
    [PAT_FNAME] + ' ' + [PAT_LNAME] AS [Name],
    [PAT_TYPE]
FROM dbo.[PATRON]
ORDER BY LOWER([PAT_TYPE]), LOWER([PAT_LNAME]), LOWER([PAT_FNAME]);


-- ---------------------------------------------------------------
-- Query
-- Count solvent-base products grouped by brand (LargeCo)
-- ---------------------------------------------------------------
SELECT
    [brand_id],
    COUNT(*) AS NumberOfSolventProducts
FROM dbo.[lgproduct]
WHERE [prod_base] = 'Solvent'
GROUP BY [brand_id]
ORDER BY NumberOfSolventProducts DESC;


-- ---------------------------------------------------------------
-- Query
-- Salary amounts shared by more than one employee
-- Uses COUNT + DISTINCT to avoid double-counting salary history
-- ---------------------------------------------------------------
SELECT
    [sal_amount],
    COUNT(DISTINCT [emp_num]) AS NumberOfEmployees
FROM dbo.[lgsalary_history]
GROUP BY [sal_amount]
HAVING COUNT(DISTINCT [emp_num]) > 1
ORDER BY NumberOfEmployees DESC, [sal_amount] DESC;


-- ---------------------------------------------------------------
-- Query
-- Most recent hire date per department — only departments with 5+ employees
-- ---------------------------------------------------------------
SELECT
    [dept_num],
    MAX([emp_hiredate]) AS MostRecentHireDate
FROM dbo.[lgemployee]
GROUP BY [dept_num]
HAVING COUNT([emp_num]) > 5;
