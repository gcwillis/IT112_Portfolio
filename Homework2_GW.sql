-- --------------------------------------------------------------------------------
-- Name: Grant Willis
-- Class: IT 112
-- Abstract: Homework 2
-- --------------------------------------------------------------------------------

-- --------------------------------------------------------------------------------
-- Options
-- --------------------------------------------------------------------------------
USE dbSQL1;     -- Get out of the master database
SET NOCOUNT ON; -- Report only errors

-- --------------------------------------------------------------------------------
-- Drop Table Commands
-- --------------------------------------------------------------------------------

-- Drop Table Statements

IF OBJECT_ID ('TCustomerJobs')		IS NOT NULL DROP TABLE TCustomerJobs
IF OBJECT_ID ('TJobs')				IS NOT NULL DROP TABLE TJobs
IF OBJECT_ID ('TCustomers')			IS NOT NULL DROP TABLE TCustomers

-- --------------------------------------------------------------------------------
-- Drop Views
-- --------------------------------------------------------------------------------

IF OBJECT_ID ('VCustomers')			IS NOT NULL DROP VIEW VCustomers
IF OBJECT_ID ('VCustomerJobs')		IS NOT NULL DROP VIEW VCustomerJobs
IF OBJECT_ID ('VCustomerNoJob')		IS NOT NULL DROP VIEW VCustomerNoJob
IF OBJECT_ID ('VCustomerJobCount')	IS NOT NULL DROP VIEW VCustomerJobCount

-- --------------------------------------------------------------------------------
-- Drop Procedures
-- --------------------------------------------------------------------------------

IF OBJECT_ID ('uspAddCustomer')		IS NOT NULL DROP PROCEDURE uspAddCustomer
IF OBJECT_ID ('uspAddJob')			IS NOT NULL DROP PROCEDURE uspAddJob

-- --------------------------------------------------------------------------------
-- Step #1 - Create Tables
-- --------------------------------------------------------------------------------

CREATE TABLE TCustomers
(
	 intCustomerID			INTEGER			NOT NULL
	,strFirstName			VARCHAR(255)	NOT NULL
	,strLastName			VARCHAR(255)	NOT NULL
	,strPhoneNumber			VARCHAR(255)	NOT NULL
	,strEmail				VARCHAR(255)	NOT NULL
	,CONSTRAINT TCustomer_PK PRIMARY KEY ( intCustomerID )
)

CREATE TABLE TJobs
(
	 intJobID				INTEGER			NOT NULL
	,strJobDescription		VARCHAR(255)	NOT NULL
	,dtmStartDate			DATE			NOT NULL
	,dtmEndDate				DATE
	,CONSTRAINT TJobs_PK PRIMARY KEY ( intJobID )
)

CREATE TABLE TCustomerJobs
(
	 intCustomerJobID		INTEGER			NOT NULL
	,intCustomerID			INTEGER			NOT NULL
	,intJobID				INTEGER			NOT NULL
	,CONSTRAINT TCustomerJobs_PK PRIMARY KEY ( intCustomerJobID )
)

-- --------------------------------------------------------------------------------
-- Step #2 - Establish Referential Integrity
-- --------------------------------------------------------------------------------
--
-- #	Child				Parent					Column
-- -    -----               ------					------
-- 1	TCustomerJobs		TCustomers				intCustomerID											
-- 2	TCustomerJobs		TJobs					intJobID


-- 1
ALTER TABLE TCustomerJobs ADD CONSTRAINT TCustomerJobs_TCustomers_FK
FOREIGN KEY ( intCustomerID ) REFERENCES TCustomers ( intCustomerID )

-- 2
ALTER TABLE TCustomerJobs ADD CONSTRAINT TCustomerJobs_TJobs_FK
FOREIGN KEY ( intJobID ) REFERENCES TJobs ( intJobID )

-- --------------------------------------------------------------------------------
-- Step #3 - Add Sample Data - INSERTS
-- --------------------------------------------------------------------------------

INSERT INTO TCustomers (intCustomerID, strFirstName, strLastName, strPhoneNumber, strEmail)
VALUES				 (1, 'John', 'Smith', '123-456-7891', 'jsmith@gmail.com')
					,(2, 'Andrew', 'Adams', '111-131-1321', 'aadams@gmail.com')
					,(3, 'Sandy', 'Anderson', '234-209-0943', 'sanderson@gmail.com')

INSERT INTO TJobs (intJobID, strJobDescription, dtmStartDate, dtmEndDate)
VALUES				 (1, 'Build a new wooden deck', '9/2/2024', NULL)
					,(2, 'Create a new concrete driveway', '9/1/2024', NULL)
					,(3, 'Install a new kitchen sink', '9/1/2024', '9/2/2024')

INSERT INTO TCustomerJobs (intCustomerJobID, intCustomerID, intJobID)
VALUES				 (1, 1, 1)
					,(2, 2, 2)
					,(3, 2, 3)
--					,(4, 2, 3)

-- --------------------------------------------------------------------------------
-- Step #4 - Create Views
-- --------------------------------------------------------------------------------

-- 1) Create a view called VCustomers that will show all customers, their name (last, first) and their email address.
GO
CREATE VIEW VCustomers
AS
SELECT
	 TC.strFirstName
	,TC.strLastName
	,TC.strEmail
FROM 
	 TCustomers AS TC

GO

-- 2)	Create a view called VCustomerJobs that will show all customers with jobs.
GO
CREATE VIEW VCustomerJobs
AS
SELECT
	 TC.strFirstName
	,TC.strLastName
	,TJ.intJobID
FROM
	 TCustomers AS TC JOIN TCustomerJobs AS TCJ
		ON TC.intCustomerID = TCJ.intCustomerID

		JOIN TJobs AS TJ
		ON TJ.intJobID = TCJ.intJobID
GO

-- 3)	Create a view called VCustomerNoJob that will show all customers without a job.
GO
CREATE VIEW VCustomerNoJob
AS
SELECT
	 TC.strFirstName
	,TC.strLastName
FROM
	 TCustomers AS TC
WHERE
	 TC.intCustomerID NOT IN (SELECT intCustomerID FROM TCustomerJobs)
GO

-- 4)	Create a view called VCustomerJobCount to show the count of jobs for each customer. 
GO
CREATE VIEW VCustomerJobCount
AS
SELECT
	 TC.strFirstName, TC.strLastName, COUNT(TCJ.intCustomerJobID) AS JobCount
FROM
	TCustomers AS TC LEFT JOIN TCustomerJobs AS TCJ
		ON TC.intCustomerID = TCJ.intCustomerID
GROUP BY 
	 TC.strFirstName
	,TC.strLastName
GO

-- 
-- --------------------------------------------------------------------------------
-- Create Stored Procedures
-- --------------------------------------------------------------------------------

-- 5)	Create the stored procedure uspAddCustomer that will add a record to TCustomers.  

GO

CREATE PROCEDURE uspAddCustomer
	 @intCustomerID		AS INTEGER OUTPUT
	,@strFirstName		AS VARCHAR(255)
	,@strLastName		AS VARCHAR(255)
	,@strPhoneNumber	AS VARCHAR(255)
	,@strEmail			AS VARCHAR(255)
AS
SET NOCOUNT ON			-- Report only errors
SET XACT_ABORT ON		-- Terminate and rollback transaction on error

BEGIN TRANSACTION

	-- Get highest customer ID and add 1
	SELECT @intCustomerID = MAX(intCustomerID) + 1
	FROM TCustomers (TABLOCKX) -- Lock table until end of transaction
	-- Default to 1 if table is empty
	SELECT @intCustomerID = COALESCE(@intCustomerID, 1)
	-- Insert values into table
	INSERT INTO TCustomers (intCustomerID, strFirstName, strLastName, strPhoneNumber, strEmail)
	VALUES (@intCustomerID, @strFirstName, @strLastName, @strPhoneNumber, @strEmail)

COMMIT TRANSACTION

GO

-- Test uspAddCustomer
--DECLARE @intCustomerID AS INTEGER = 0;
--EXECUTE uspAddCustomer @intCustomerID OUTPUT, 'Martin', 'Morgan', '542-124-0912', 'mmorgan@gmail.com'
--PRINT 'Customer ID = ' + CONVERT( VARCHAR, @intCustomerID)
--SELECT * FROM TCustomers

-- 6)	Create the stored procedure uspAddJob that will add a record to TJobs.  

GO

CREATE PROCEDURE uspAddJob
	 @intJobID				AS INTEGER OUTPUT
	,@strJobDescription		AS VARCHAR(255)
	,@dtmStartDate			AS DATE
	,@dtmEndDate			AS DATE
AS
SET NOCOUNT ON			-- Report only errors
SET XACT_ABORT ON		-- Terminate and rollback transaction on error

BEGIN TRANSACTION

	-- Get highest job ID and add 1
	SELECT @intJobID = MAX(intJobID) + 1
	FROM TJobs (TABLOCKX) -- Lock table until end of transaction
	-- Defualt to 1 if table is empty
	SELECT @intJobID = COALESCE(@intJobID, 1)
	-- Insert values into table
	INSERT INTO TJobs (intJobID, strJobDescription, dtmStartDate, dtmEndDate)
	VALUES (@intJobID, @strJobDescription, @dtmStartDate, @dtmEndDate)

COMMIT TRANSACTION

GO

-- Test uspAddJob
--DECLARE @intJobID AS INTEGER = 0;
--EXECUTE uspAddJob @intJobID OUTPUT, 'Replace a lightbulb', '9/10/23', '9/10/24'
--PRINT 'Job ID = ' + CONVERT(VARCHAR, @intJobID)
--SELECT * FROM TJobs
