-- ============================================================
-- Set 07 — Database Design (DDL & DML)
-- Topics: CREATE TABLE, ALTER TABLE, INSERT, UPDATE, DROP, Foreign Keys
-- Databases: Custom tables created from scratch
-- ============================================================


-- ============================================================
-- PART 1 — Employee Table DDL & DML Exercises
-- ============================================================

-- Pre-work: clean slate
DROP TABLE IF EXISTS EMP_1;
DROP TABLE IF EXISTS EMP_2;
DROP TABLE IF EXISTS EMP_3;
DROP TABLE IF EXISTS EMPLOYEE;

-- Base EMPLOYEE table used throughout Part 1
CREATE TABLE EMPLOYEE (
    EMP_NUM      CHAR(3)      NOT NULL PRIMARY KEY,
    EMP_LNAME    VARCHAR(15)  NOT NULL,
    EMP_FNAME    VARCHAR(15)  NOT NULL,
    EMP_INITIAL  CHAR(1),
    EMP_HIRE_DATE DATE,
    JOB_CODE     CHAR(3)
);

INSERT INTO EMPLOYEE VALUES ('101', 'News',      'John',    'M', '2000-06-06', 502);
INSERT INTO EMPLOYEE VALUES ('102', 'Senior',    'Anne',    'B', '2000-08-13', 501);
INSERT INTO EMPLOYEE VALUES ('103', 'Alonzo',    'Maria',   'D', '2001-01-12', 500);
INSERT INTO EMPLOYEE VALUES ('104', 'Whelan',    'Bruce',   'K', '2001-01-20', 501);
INSERT INTO EMPLOYEE VALUES ('105', 'Smithson',  'Betty',   'J', '2001-01-12', 503);
INSERT INTO EMPLOYEE VALUES ('106', 'Jansen',    'Mary',    'R', '2001-01-20', 504);
INSERT INTO EMPLOYEE VALUES ('107', 'Alberts',   'James',   'B', '2001-01-12', 505);
INSERT INTO EMPLOYEE VALUES ('108', 'Johnson',   'Delbert', 'K', '2001-01-20', 506);
INSERT INTO EMPLOYEE VALUES ('109', 'Smith',     'George',  'M', '2001-01-12', 507);
INSERT INTO EMPLOYEE VALUES ('110', 'Williams',  'Angie',   'L', '2005-01-04', 510);

SELECT * FROM dbo.[EMPLOYEE];


-- ---------------------------------------------------------------
-- -- Create EMP_1 table with FK to JOB_1, insert two seed rows
-- ---------------------------------------------------------------
CREATE TABLE EMP_1 (
    EMP_NUM      CHAR(3)      NOT NULL PRIMARY KEY,
    EMP_LNAME    VARCHAR(15)  NOT NULL,
    EMP_FNAME    VARCHAR(15)  NOT NULL,
    EMP_INITIAL  CHAR(1),
    EMP_HIREDATE DATE,
    JOB_CODE     VARCHAR(3),
    CONSTRAINT FK_EMP1_JOB
        FOREIGN KEY (JOB_CODE) REFERENCES JOB_1 (JOB_CODE)
);

INSERT INTO EMP_1 (EMP_NUM, EMP_LNAME, EMP_FNAME, EMP_INITIAL, EMP_HIREDATE, JOB_CODE)
VALUES ('101', 'News',   'John',  'G', '2000-11-08', '502');

INSERT INTO EMP_1 (EMP_NUM, EMP_LNAME, EMP_FNAME, EMP_INITIAL, EMP_HIREDATE, JOB_CODE)
VALUES ('102', 'Senior', 'David', 'H', '1999-07-12', '501');

SELECT * FROM dbo.[EMP_1];


-- ---------------------------------------------------------------
-- -- Bulk-insert remaining employees from EMPLOYEE into EMP_1
-- ---------------------------------------------------------------
INSERT INTO EMP_1 (EMP_NUM, EMP_LNAME, EMP_FNAME, EMP_INITIAL, EMP_HIREDATE, JOB_CODE)
SELECT EMP_NUM, EMP_LNAME, EMP_FNAME, EMP_INITIAL, EMP_HIRE_DATE, JOB_CODE
FROM EMPLOYEE
WHERE EMP_NUM IN ('103','104','105','106','107','108','109');

SELECT * FROM EMP_1;


-- ---------------------------------------------------------------
-- -- Alter EMP_2 to add new columns: EMP_PCT and PROJ_NUM
-- ---------------------------------------------------------------
ALTER TABLE EMP_2 ADD EMP_PCT  DECIMAL(4,2);
ALTER TABLE EMP_2 ADD PROJ_NUM CHAR(3);


-- ============================================================
-- PART 2 — Customer, Invoice, and Order Table Exercises
-- ============================================================

-- ---------------------------------------------------------------
-- Ch8 -- Create CUSTOMER table, insert two rows, add 'New_Customer' column
-- ---------------------------------------------------------------
CREATE TABLE dbo.CUSTOMER (
    CUST_NUM     INT           PRIMARY KEY,
    CUST_LNAME   VARCHAR(30)   NOT NULL,
    CUST_FNAME   VARCHAR(30)   NOT NULL,
    CUST_BALANCE DECIMAL(8,2)  NOT NULL
);

INSERT INTO dbo.CUSTOMER (CUST_NUM, CUST_LNAME, CUST_FNAME, CUST_BALANCE)
VALUES (1000, 'Smith',  'Jeanne', 1050.11);

INSERT INTO dbo.CUSTOMER (CUST_NUM, CUST_LNAME, CUST_FNAME, CUST_BALANCE)
VALUES (1001, 'Ortega', 'Juan',    840.92);

SELECT * FROM dbo.CUSTOMER;

-- Add New_Customer flag column and populate it
ALTER TABLE dbo.CUSTOMER ADD New_Customer VARCHAR(3);

UPDATE dbo.CUSTOMER SET New_Customer = 'Yes' WHERE CUST_LNAME = 'Smith';
UPDATE dbo.CUSTOMER SET New_Customer = 'No'  WHERE CUST_LNAME = 'Ortega';

SELECT * FROM dbo.CUSTOMER;


-- ---------------------------------------------------------------
-- Ch8 -- Create INVOICE table (FK to CUSTOMER), insert rows, add 'Invoice_Paid' column
-- ---------------------------------------------------------------
CREATE TABLE dbo.INVOICE (
    INV_NUM    INT            PRIMARY KEY,
    CUST_NUM   INT            NOT NULL,
    INV_DATE   DATE           NOT NULL,
    INV_AMOUNT DECIMAL(10,2)  NOT NULL,
    CONSTRAINT FK_INVOICE_CUSTOMER
        FOREIGN KEY (CUST_NUM) REFERENCES dbo.CUSTOMER(CUST_NUM)
);

INSERT INTO dbo.INVOICE VALUES (8000, 1000, CONVERT(DATE, '23-Mar-16', 106), 235.89);
INSERT INTO dbo.INVOICE VALUES (8001, 1001, CONVERT(DATE, '23-Mar-16', 106), 312.82);
INSERT INTO dbo.INVOICE VALUES (8002, 1001, CONVERT(DATE, '30-Apr-16', 106), 528.10);
INSERT INTO dbo.INVOICE VALUES (8003, 1001, CONVERT(DATE, '12-Apr-16', 106), 194.78);
INSERT INTO dbo.INVOICE VALUES (8004, 1001, CONVERT(DATE, '23-Apr-16', 106), 619.44);

SELECT * FROM dbo.[INVOICE];

-- Add Invoice_Paid column and populate
ALTER TABLE dbo.INVOICE ADD Invoice_Paid VARCHAR(3);

UPDATE dbo.INVOICE SET Invoice_Paid = 'Yes' WHERE CUST_NUM = 1000;
UPDATE dbo.INVOICE SET Invoice_Paid = 'No'  WHERE CUST_NUM = 1001;

SELECT * FROM dbo.INVOICE;


-- ---------------------------------------------------------------
-- Query
-- Create an empty ORDER table with proper data types and constraints
-- Note: ORDER is a reserved keyword — wrapped in square brackets
-- ---------------------------------------------------------------
CREATE TABLE dbo.[ORDER] (
    Order_Num     INT             PRIMARY KEY,
    Order_Details VARCHAR(100)    NOT NULL,
    Order_Date    DATE            NOT NULL,
    Order_Total   DECIMAL(10,2)   NOT NULL
);

SELECT * FROM dbo.[ORDER];
