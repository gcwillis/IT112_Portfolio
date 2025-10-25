-- --------------------------------------------------------------------------------
-- Name: Grant Willis
-- Class: IT 112
-- Abstract: Homework 4
-- --------------------------------------------------------------------------------

-- --------------------------------------------------------------------------------
-- Options
-- --------------------------------------------------------------------------------
USE dbSQL1;     -- Get out of the master database
SET NOCOUNT ON; -- Report only errors

-- --------------------------------------------------------------------------------
-- Drop Tables
-- --------------------------------------------------------------------------------
IF OBJECT_ID( 'TPayrolls' )						IS NOT NULL DROP TABLE  TPayrolls
IF OBJECT_ID( 'TSalaries' )						IS NOT NULL DROP TABLE	TSalaries
IF OBJECT_ID( 'THours' )						IS NOT NULL DROP TABLE	THours
IF OBJECT_ID( 'THourlyPayRate' )				IS NOT NULL DROP TABLE	THourlyPayRate
IF OBJECT_ID( 'TTaxRates' )						IS NOT NULL DROP TABLE	TTaxRates
IF OBJECT_ID( 'TEmployees' )					IS NOT NULL DROP TABLE	TEmployees
IF OBJECT_ID( 'TPayrollStatuses' )				IS NOT NULL DROP TABLE	TPayrollStatuses



-- --------------------------------------------------------------------------------
-- Drop Procedures
-- --------------------------------------------------------------------------------

IF OBJECT_ID( 'uspGetGrossPay')					IS NOT NULL DROP PROCEDURE uspGetGrossPay
IF OBJECT_ID( 'uspCalculateSalary')				IS NOT NULL DROP PROCEDURE uspCalculateSalary
IF OBJECT_ID( 'uspCalculateHourly')				IS NOT NULL DROP PROCEDURE uspCalculateHourly
IF OBJECT_ID( 'uspCalculateTaxes')				IS NOT NULL DROP PROCEDURE uspCalculateTaxes
IF OBJECT_ID( 'uspAddPayroll')					IS NOT NULL DROP PROCEDURE uspAddPayroll

-- --------------------------------------------------------------------------------
-- Step #1: Create Tables
-- --------------------------------------------------------------------------------
CREATE TABLE TEmployees
(
	 intEmployeeID			INTEGER			NOT NULL
	,intPayrollStatusID		INTEGER			NOT NULL		--hourly or salary
	,strEmployeeID			VARCHAR(50)		NOT NULL		--actual employee ID
	,strFirstName			VARCHAR(50)		NOT NULL
	,strLastName			VARCHAR(50)		NOT NULL
	,strAddress				VARCHAR(50)		NOT NULL
	,strCity				VARCHAR(50)		NOT NULL
	,strState				VARCHAR(50)		NOT NULL
	,strZip					VARCHAR(50)		NOT NULL
	,CONSTRAINT TEmployees_PK PRIMARY KEY ( intEmployeeID )

)

CREATE TABLE TPayrollStatuses
(
	 intPayrollStatusID		INTEGER			NOT NULL
	,strStatus				VARCHAR(1)		NOT NULL		--S for salary and H for hourly are only values allowed
	,strDescription			VARCHAR(50)		NOT NULL
	,CONSTRAINT TPayrollStatuses_PK PRIMARY KEY ( intPayrollStatusID	)
	,CONSTRAINT CK_PayrollStatus CHECK ( strStatus = 'H' OR strStatus = 'S')		-- ********CHECK CONSTRAINT ******keeps input to S or H only
)


CREATE TABLE THourlyPayRate
(
	 intEmployeeRateID		INTEGER			NOT NULL
	,intEmployeeID			INTEGER			NOT NULL
	,monRate				MONEY			NOT NULL
	,CONSTRAINT THourlyPayRate_PK PRIMARY KEY ( intEmployeeRateID )
	,CONSTRAINT UQ_EmployeeID UNIQUE( intEmployeeID  )  -- EMPLOYEES SHOULD ONLY HAVE 1 HOURLY RATE
)

CREATE TABLE TSalaries
(
	 intSalaryID			INTEGER			NOT NULL
	,intEmployeeID			INTEGER			NOT NULL
	,monSalary				MONEY			NOT NULL
	,intFrequency			INTEGER			NOT NULL  -- frequency of pay periods # per year for our purpose 52 but could change
	,CONSTRAINT TSalaries_PK PRIMARY KEY ( intSalaryID )
	,CONSTRAINT UQ_intEmployeeID UNIQUE( intEmployeeID  )  -- EMPLOYEES SHOULD ONLY HAVE 1 SALARY

)

CREATE TABLE THours
(
	 intHourID				INTEGER			NOT NULL
	,intEmployeeID			INTEGER			NOT NULL
	,dtmEndDate				DATETIME		NOT NULL	-- date pay period ends
	,decHours				DECIMAL(6, 2)	NOT NULL	-- HOURS WORKED THIS PERIOD (6, 2) is referred to as the precision and scale of the decimal
	,CONSTRAINT THours_PK PRIMARY KEY ( intHourID )		-- precision is the total digits and scale is the # of digits to the right of the decimal
														-- in this case we have 6 total with 2 right of the decimal 1962.53 is how it would look
)

CREATE TABLE TTaxRates
(
	 intTaxRateID			INTEGER					NOT NULL
	,intEmployeeID			INTEGER					NOT NULL
	,decStateRate			DECIMAL(6, 2)			NOT NULL  -- State income tax rate
	,decLocalRate			DECIMAL(6, 2)			NOT NULL  -- Local income tax rate
	,CONSTRAINT TTaxRates_PK PRIMARY KEY ( intTaxRateID )

)

-- 2)	Create a Table called TPayrolls. This table should hold employee ID, gross pay (weekly), federal tax, state tax, local tax and the current date (Use GetDate()) for the value on this). Use the IDENTITY property for the PK key column in TPayrolls.
CREATE TABLE TPayrolls
(

	 intPayrollID			INTEGER IDENTITY	NOT NULL
	,intEmployeeID			INTEGER				NOT NULL
	,monGrossPay			MONEY				NOT NULL
	,monFederalTaxAmount	MONEY				NOT NULL
	,monStateTaxAmount		MONEY				NOT NULL
	,monLocalTaxAmount		MONEY				NOT NULL
	,dtmPayrollDate			DATE				NOT NULL
	,CONSTRAINT TPayrolls_PK PRIMARY KEY ( intPayrollID )
)



-- --------------------------------------------------------------------------------
-- Step #2: Identify and Create Foreign Keys
-- --------------------------------------------------------------------------------
--
-- #	Child								Parent						Column(s)
-- -	-----								------						---------
-- 1	TEmployees							TPayrollStatuses			intPayrollStatusID
-- 2	THourlyPayRate						TEmployees					intEmployeeID
-- 3	TSalaries							TEmployees					intEmployeeID
-- 4	THours								TEmployees					intEmployeeID
-- 5	TTaxRates							TEmployees					intEmployeeID


-- 1
ALTER TABLE TEmployees ADD CONSTRAINT TEmployees_TPayrollStatuses_FK
FOREIGN KEY ( intPayrollStatusID ) REFERENCES TPayrollStatuses ( intPayrollStatusID )

-- 2
ALTER TABLE THourlyPayRate ADD CONSTRAINT THourlyPayRate_TEmployees_FK
FOREIGN KEY ( intEmployeeID ) REFERENCES TEmployees ( intEmployeeID )

-- 3
ALTER TABLE TSalaries ADD CONSTRAINT TSalaries_TEmployees_FK
FOREIGN KEY ( intEmployeeID ) REFERENCES TEmployees ( intEmployeeID )

-- 4
ALTER TABLE THours ADD CONSTRAINT THours_TEmployees_FK
FOREIGN KEY ( intEmployeeID ) REFERENCES TEmployees ( intEmployeeID )

-- 5
ALTER TABLE TTaxRates ADD CONSTRAINT TTaxRates_TEmployees_FK
FOREIGN KEY ( intEmployeeID ) REFERENCES TEmployees ( intEmployeeID )

-- --------------------------------------------------------------------------------
-- Step #3: Add data
-- --------------------------------------------------------------------------------
INSERT INTO TPayrollStatuses ( intPayrollStatusID, strStatus, strDescription )
VALUES	 ( 1, 'S', 'Salary' )
		,( 2, 'H', 'Hourly')

INSERT INTO TEmployees ( intEmployeeID, intPayrollStatusID, strEmployeeID, strFirstName, strLastName, strAddress, strCity, strState, strZip )
VALUES	 ( 1, 1, 'AC1524', 'James', 'Allen', '1979 Park Place', 'Cincinnati', 'Oh', '45208' )
		,( 2, 2, 'MN0195', 'Sally', 'Frye', '196 Main St.', 'Milford', 'Oh', '45232' )
		,( 3, 1, 'HR5243', 'Fred', 'Mening', '19 Ft Wayne Ave.', 'West Chester', 'Oh', '45069' )
		,( 4, 2, 'MN0645', 'Bill', 'Leford', '174 Chance Ave', 'Cold Spring', 'Ky', '44038' )
		,( 5, 2, 'SH0326', 'Susan', 'Maelle', '109 Forrest St.', 'Lawrenceburg', 'In', '43098' )
		,( 6, 1, 'EX26410', 'John', 'Snowden', '1709 ALes Lane', 'Milan', 'In', '43168' )


INSERT INTO THourlyPayRate ( intEmployeeRateID, intEmployeeID, monRate )
VALUES	 ( 1, 2, 10.00 )
		,( 2, 4, 11.86 )
		,( 3, 5, 10.00 )

INSERT INTO TSalaries ( intSalaryID, intEmployeeID, monSalary, intFrequency )
VALUES	 ( 1, 1, 90000.00, 52 )
		,( 2, 3, 45597.29, 52 )
		,( 3, 6, 255597.29, 52 )

INSERT INTO THours ( intHourID, intEmployeeID, dtmEndDate, decHours )
VALUES	 ( 1, 2, '1/19/2019', 46.25 )
		,( 2, 4, '1/19/2019', 42.55 )
		,( 3, 5, '1/19/2019', 38.00 )
		,( 4, 2, '1/26/2019', 40.00 )
		,( 5, 1, '1/26/2019', 49.89 )
		,( 6, 2, '1/26/2019', 30.00 )
		,( 7, 3, '1/26/2019', 49.89 )
		,( 8, 4, '1/26/2019', 51.23 )
		,( 9, 5, '1/26/2019', 50.00 )
		,( 10, 6, '1/26/2019', 51.23 )

INSERT INTO TTaxRates ( intTaxRateID, intEmployeeID, decStateRate, decLocalRate )
VALUES	 ( 1, 1, 0.0495, 0.021 )
		,( 2, 2, 0.0495, 0.021 )
		,( 3, 3, 0.0495, 0.021 )
		,( 4, 4, 0.055, 0.021 )
		,( 5, 5, 0.0323, 0.021 )
		,( 6, 6, 0.0323, 0.021 )


-- 1)	Create the stored procedure uspCalculateTaxes that will accept employee ID and weekly gross pay 

GO

CREATE PROCEDURE uspCalculateTaxes
	 @intEmployeeID			AS INTEGER
	,@monGrossPay			AS MONEY 	
	,@monFederalTaxAmount	AS MONEY OUTPUT
	,@monStateTaxAmount		AS MONEY OUTPUT
	,@monLocalTaxAmount		AS MONEY OUTPUT

AS

SET XACT_ABORT ON	-- Terminate and rollback entire transaction on error

BEGIN

	DECLARE @decStateRate AS DECIMAL
	DECLARE @decLocalRate AS DECIMAL
	
	DECLARE GetTaxRates CURSOR LOCAL FOR
	SELECT decStateRate, decLocalRate FROM TTaxRates
	WHERE intEmployeeID = @intEmployeeID

	OPEN GetTaxRates

	FETCH GetTaxRates
	INTO @decStateRate, @decLocalRate

	CLOSE GetTaxRates

	SET @monStateTaxAmount = @monGrossPay * @decStateRate
	SET @monLocalTaxAmount = @monGrossPay * @decLocalRate
		
	-- Gross weekly pay < 961.54 the tax rate will be .07
	-- Gross weekly pay between 961.54 and 1923.08 the tax rate will be .08
	-- Gross weekly pay > 1923.08 the tax rate will be .09

	IF @monGrossPay < 961.54
		BEGIN
			
			SET @monFederalTaxAmount = @monGrossPay * .07

		END
	ELSE
		IF @monGrossPay > 1923.08
			BEGIN
				
				SET @monFederalTaxAmount = @monGrossPay * .09

			END
		ELSE
			BEGIN
				
				SET @monFederalTaxAmount = @monGrossPay * .08

			END

END

GO

-- 3)	Create the stored procedure uspAddPayroll.
GO

CREATE PROCEDURE uspAddPayroll
	 @intPayrollID			AS INTEGER
	,@intEmployeeID			AS INTEGER
	,@monGrossPay			AS MONEY
	,@monFederalTaxAmount	AS MONEY
	,@monStateTaxAmount		AS MONEY
	,@monLocalTaxAmount		AS MONEY
	,@dtmPayrollDate		AS DATE
AS

SET XACT_ABORT ON -- Terminate and rollback entire transaction on error

BEGIN TRANSACTION

INSERT INTO TPayrolls WITH (TABLOCKX) (intEmployeeID, monGrossPay, monFederalTaxAmount, monStateTaxAmount, monLocalTaxAmount, dtmPayrollDate)
VALUES (@intEmployeeID, @monGrossPay, @monFederalTaxAmount, @monStateTaxAmount, @monLocalTaxAmount, @dtmPayrollDate)

SELECT @intPayrollID = MAX(intPayrollID)
FROM TPayrolls

COMMIT TRANSACTION

GO


GO

CREATE PROCEDURE uspCalculateSalary
	 @monGrossSalary	AS MONEY  OUTPUT
	,@monSalary 		AS MONEY 
	,@intFrequency		AS INTEGER
AS

SET XACT_ABORT ON	-- Terminate and rollback entire transaction on error

BEGIN

	SET @monGrossSalary = @monSalary / @intFrequency

END

GO


CREATE PROCEDURE uspCalculateHourly
	 @monGrossPay		AS MONEY  OUTPUT
	,@decHours	 		AS DECIMAL(10, 2) 
	,@decRate			AS DECIMAL(10, 2)
AS

SET XACT_ABORT ON	-- Terminate and rollback entire transaction on error

BEGIN

	IF @decHours > 40
		SET @monGrossPay = 	((@decHours - 40) * @decRate * 1.5) + (40 * @decRate)
	ELSE
		SET @monGrossPay = @decHours * @decRate
		
		

END


GO

CREATE PROCEDURE uspGetGrossPay
		 @monGrossPay		AS MONEY  OUTPUT
		,@intEmployeeID 	AS INTEGER
AS

SET XACT_ABORT ON	-- Terminate and rollback entire transaction on error

BEGIN

	DECLARE @monSalary			AS MONEY
	DECLARE @intPayrollStatusID AS INT	
	DECLARE @intFrequency		AS INTEGER
	DECLARE @decHours			AS DECIMAL(10, 2)
	DECLARE @monRate			AS MONEY
	--Get payroll status
	DECLARE PayStatus CURSOR LOCAL FOR
	SELECT intPayrollStatusID FROM TEmployees
	WHERE intEmployeeID = @intEmployeeID	

	OPEN PayStatus

	FETCH FROM PayStatus
	INTO @intPayrollStatusID	

	Close PayStatus
	--Get salary and pay freqeuncy
	DECLARE Salary CURSOR LOCAL FOR
	SELECT monSalary, intFrequency FROM TSalaries
	WHERE intEmployeeID = @intEmployeeID

	DECLARE Hourly CURSOR LOCAL FOR
	SELECT TER.monRate, TH.decHours FROM THourlyPayRate AS TER, THours AS TH
	WHERE TER.intEmployeeID = TH.intEmployeeID
	AND TH.intHourID IN (SELECT MAX(intHourID) FROM THours WHERE intEmployeeID = @intEmployeeID)

	IF @intPayrollStatusID = 1
		BEGIN
		--call Salary
			OPEN Salary

			FETCH FROM Salary
			INTO @monSalary, @intFrequency		

			CLOSE Salary

			EXECUTE uspCalculateSalary @monGrossPay OUTPUT, @monSalary, @intFrequency
		END
	ELSE
		BEGIN
		--call Hourly
			OPEN Hourly

			FETCH Hourly
			INTO @monRate, @decHours

			CLOSE Hourly
			--call stored proc to calculate hourly pay
			EXECUTE	uspCalculateHourly @monGrossPay OUTPUT, @decHours, @monRate
		END
		
		DECLARE @monFederalTaxAmount AS MONEY
		DECLARE @monStateTaxAmount AS MONEY
		DECLARE @monlocalTaxAmount AS MONEY
		EXECUTE uspCalculateTaxes @intEmployeeID, @monGrossPay, @monFederalTaxAmount OUTPUT, @monStateTaxAmount OUTPUT, @monlocalTaxAmount OUTPUT

		DECLARE @intPayrollID AS INTEGER
		DECLARE @dtmPayrollDate AS DATE = GETDATE()
		EXECUTE uspAddpayroll @intPayrollID, @intEmployeeID, @monGrosspay, @monFederalTaxAmount, @monStateTaxAmount, @monlocalTaxAmount, @dtmPayrollDate
	END
Go


DECLARE @monGrossPay AS MONEY
EXECUTE uspGetGrossPay @monGrossPay OUTPUT, 1
Print 'Gross Pay = ' + CAST(@monGrossPay as VARCHAR(50))

EXECUTE uspGetGrossPay @monGrossPay OUTPUT, 2
Print 'Gross Pay = ' + CAST(@monGrossPay as VARCHAR(50))

EXECUTE uspGetGrossPay @monGrossPay OUTPUT, 3
Print 'Gross Pay = ' + CAST(@monGrossPay as VARCHAR(50))

EXECUTE uspGetGrossPay @monGrossPay OUTPUT, 4
Print 'Gross Pay = ' + CAST(@monGrossPay as VARCHAR(50))

EXECUTE uspGetGrossPay @monGrossPay OUTPUT, 5
Print 'Gross Pay = ' + CAST(@monGrossPay as VARCHAR(50))

EXECUTE uspGetGrossPay @monGrossPay OUTPUT, 6
Print 'Gross Pay = ' + CAST(@monGrossPay as VARCHAR(50))

SELECT * FROM TPayrolls











