-- --------------------------------------------------------------------------------
-- Name: Grant Willis
-- Class: IT 112
-- Abstract: Homework 1
-- --------------------------------------------------------------------------------

-- --------------------------------------------------------------------------------
-- Options
-- --------------------------------------------------------------------------------
USE dbSQL1;     -- Get out of the master database
SET NOCOUNT ON; -- Report only errors

-- --------------------------------------------------------------------------------
-- Drop Table Commands
-- --------------------------------------------------------------------------------

-- Drop Tdable Statements

IF OBJECT_ID ('TCustomerJobs')		IS NOT NULL DROP TABLE TCustomerJobs
IF OBJECT_ID ('TJobs')				IS NOT NULL DROP TABLE TJobs
IF OBJECT_ID ('TCustomers')			IS NOT NULL DROP TABLE TCustomers

-- --------------------------------------------------------------------------------
-- Create Tables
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
-- Establish Referential Integrity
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
-- Add Sample Data - INSERTS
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
-- SELECT from Sample Data 
-- --------------------------------------------------------------------------------

SELECT TJ.intJobID, TJ.strJobDescription, TC.intCustomerID, TC.strFirstName, TC.strLastName

FROM TCustomers AS TC JOIN TCustomerJobs AS TCJ
	ON TC.intCustomerID = TCJ.intCustomerID

	JOIN TJobs AS TJ
	ON TJ.intJobID = TCJ.intJobID

SELECT TJ.intJobID, TJ.strJobDescription, TJ.dtmStartDate, TJ.dtmEndDate

FROM TJobs AS TJ

WHERE TJ.dtmEndDate IS NULL

-- --------------------------------------------------------------------------------
-- UPDATE Sample Data 
-- --------------------------------------------------------------------------------

SELECT intJobID, dtmStartDate, dtmEndDate FROM TJobs

UPDATE TJobs
SET dtmEndDate = '9/2/2024'
WHERE intJobID = 2

SELECT intJobID, dtmStartDate, dtmEndDate FROM TJobs