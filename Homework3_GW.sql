-- --------------------------------------------------------------------------------
-- Name: Grant Willis
-- Class: IT 112
-- Abstract: Homework 3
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

IF OBJECT_ID ('uspAddCustomer')			IS NOT NULL DROP PROCEDURE uspAddCustomer
IF OBJECT_ID ('uspAddJob')				IS NOT NULL DROP PROCEDURE uspAddJob
IF OBJECT_ID ('uspAddCustomerJob')		IS NOT NULL DROP PROCEDURE uspAddCustomerJob
IF OBJECT_ID ('uspAddCustomerAndJob')	IS NOT NULL DROP PROCEDURE uspAddCustomerAndJob 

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
	 intCustomerJobID		INTEGER	IDENTITY		NOT NULL
	,intCustomerID			INTEGER					NOT NULL
	,intJobID				INTEGER					NOT NULL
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



-- --------------------------------------------------------------------------------
-- Step #4 - Create Stored Procedures
-- --------------------------------------------------------------------------------

--	Create the stored procedure uspAddCustomer that will add a record to TCustomers.  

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

 --Test uspAddCustomer
--DECLARE @intCustomerID AS INTEGER = 0;
--EXECUTE uspAddCustomer @intCustomerID OUTPUT, 'Martin', 'Morgan', '542-124-0912', 'mmorgan@gmail.com'
--PRINT 'Customer ID = ' + CONVERT( VARCHAR, @intCustomerID)
--SELECT * FROM TCustomers

 --	Create the stored procedure uspAddJob that will add a record to TJobs.  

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

--	 Get highest job ID and add 1
	SELECT @intJobID = MAX(intJobID) + 1
	FROM TJobs (TABLOCKX) -- Lock table until end of transaction
--	 Defualt to 1 if table is empty
	SELECT @intJobID = COALESCE(@intJobID, 1)
--	 Insert values into table
	INSERT INTO TJobs (intJobID, strJobDescription, dtmStartDate, dtmEndDate)
	VALUES (@intJobID, @strJobDescription, @dtmStartDate, @dtmEndDate)

COMMIT TRANSACTION

GO

-- Test uspAddJob
--DECLARE @intJobID AS INTEGER = 0;
--EXECUTE uspAddJob @intJobID OUTPUT, 'Replace a lightbulb', '9/10/23', '9/10/24'
--PRINT 'Job ID = ' + CONVERT(VARCHAR, @intJobID)
--SELECT * FROM TJobs


-- 1)	Create the stored procedure uspAddCustomerJob that will add a record to TCustomerJobs. 

GO

CREATE PROCEDURE uspAddCustomerJob
	 @intCustomerJobID		AS INTEGER OUTPUT
	,@intCustomerID			AS INTEGER
	,@intJobID				AS INTEGER
AS
SET NOCOUNT ON			-- Report only errors
SET XACT_ABORT ON		-- Terminate and rollback transaction on error

BEGIN TRANSACTION

INSERT INTO TCustomerJobs WITH (TABLOCKX) (intCustomerID, intJobID)
VALUES (@intCustomerID, @intJobID)

SELECT @intCustomerJobID = MAX(intCustomerJobID)
FROM TCustomerJobs

COMMIT TRANSACTION

GO

-- Test uspAddCustomerJob
--SELECT * FROM TCustomerJobs
--DECLARE @intCustomerJobID AS INTEGER = 0
--EXECUTE uspAddCustomerJob @intCustomerJobID OUTPUT, 3, 2
--SELECT * FROM TCustomerJobs

-- 2)	Create the stored procedure uspAddCustomerAndJob that will add a customer to TCustomers, add a Job to TJobs and add a record to TCustomerJobs to join the new customer and job. 

GO

CREATE PROCEDURE uspAddCustomerAndJob
	 @intCustomerJobID		AS INTEGER OUTPUT
	,@strFirstName			AS VARCHAR(255)
	,@strLastName			AS VARCHAR(255)
	,@strPhoneNumber		AS VARCHAR(255)
	,@strEmail				AS VARCHAR(255)
	,@strJobDescription		AS VARCHAR(255)
	,@dtmStartDate			AS DATE
	,@dtmEndDate			AS DATE
AS
SET NOCOUNT ON			-- Report only errors
SET XACT_ABORT ON		-- Terminate and rollback transaction on error

BEGIN TRANSACTION

	DECLARE @intCustomerID AS INTEGER
	DECLARE @intJobID AS INTEGER

	EXECUTE uspAddCustomer @intCustomerID OUTPUT, @strFirstName, @strLastName, @strPhoneNumber, @strEmail

	EXECUTE uspAddJob @intJobID OUTPUT, @strJobDescription, @dtmStartDate, @dtmEndDate

	EXECUTE uspAddCustomerJob @intCustomerJobID OUTPUT, @intCustomerID, @intJobID

COMMIT TRANSACTION

GO

-- Test uspAddCustomerAndJob
--SELECT * FROM TCustomers
--SELECT * FROM TJobs
--SELECT * FROM TCustomerJobs

--DECLARE @intCustomerJobID AS INTEGER
--EXECUTE uspAddCustomerAndJob @intCustomerJobID OUTPUT, 'Jack', 'Smith', '513-345-0932', 'jsmith@gmail.com', 'Deck repair', '9/16/2024', '9/18/2024'

--SELECT * FROM TCustomers
--SELECT * FROM TJobs
--SELECT * FROM TCustomerJobs

