-- --------------------------------------------------------------------------------
-- Name: Grant Willis
-- Class: IT 112
-- Abstract: Final Project
-- --------------------------------------------------------------------------------

-- --------------------------------------------------------------------------------
-- Options
-- --------------------------------------------------------------------------------
USE dbSQL1;     -- Get out of the master database
SET NOCOUNT ON; -- Report only errors

-- --------------------------------------------------------------------------------
--	Step #3 : Drop Table Commands
-- --------------------------------------------------------------------------------

-- Drop Table Statements

IF OBJECT_ID ('TDrugKits')			IS NOT NULL DROP TABLE TDrugKits
IF OBJECT_ID ('TVisits')			IS NOT NULL DROP TABLE TVisits
IF OBJECT_ID ('TPatients')			IS NOT NULL DROP TABLE TPatients
IF OBJECT_ID ('TSites')				IS NOT NULL DROP TABLE TSites
IF OBJECT_ID ('TRandomCodes')		IS NOT NULL DROP TABLE TRandomCodes
IF OBJECT_ID ('TVisitTypes')		IS NOT NULL DROP TABLE TVisitTypes
IF OBJECT_ID ('TWithdrawReasons')	IS NOT NULL DROP TABLE TWithdrawReasons
IF OBJECT_ID ('TGenders')			IS NOT NULL DROP TABLE TGenders
IF OBJECT_ID ('TStates')			IS NOT NULL DROP TABLE TStates
IF OBJECT_ID ('TStudies')			IS NOT NULL DROP TABLE TStudies

-- --------------------------------------------------------------------------------
--	Step #1 : Create Tables
-- --------------------------------------------------------------------------------

CREATE TABLE TStudies
(
	 intStudyID			INTEGER			NOT NULL
	,strStudyDesc		VARCHAR(5)		NOT NULL
	,CONSTRAINT TStudies_PK PRIMARY KEY ( intStudyID )
)

CREATE TABLE TSites
(
	 intSiteID			INTEGER			NOT NULL
	,intSiteNumber		INTEGER			NOT NULL
	,intStudyID			INTEGER			NOT NULL
	,strName			VARCHAR(255)	NOT NULL
	,strAddress			VARCHAR(255)	NOT NULL
	,strCity			VARCHAR(255)	NOT NULL
	,intStateID			INTEGER			NOT NULL
	,strZip				VARCHAR(5)		NOT NULL
	,strPhone			VARCHAR(20)		NOT NULL
	,CONSTRAINT TSites_PK PRIMARY KEY ( intSiteID )
)

CREATE TABLE TPatients
(
	 intPatientID		INTEGER			NOT NULL
	,intPatientNumber	INTEGER			NOT NULL
	,intSiteID			INTEGER			NOT NULL
	,dtmDOB				DATE			NOT NULL
	,intGenderID		INTEGER			NOT NULL
	,intWeight			INTEGER			NOT NULL
	,intRandomCodeID	INTEGER
	,CONSTRAINT TPatients_PK PRIMARY KEY ( intPatientID )
)

CREATE TABLE TVisitTypes
(
	 intVisitTypeID		INTEGER			NOT NULL
	,strVisitDesc		VARCHAR(20)		NOT NULL
	,CONSTRAINT TVisitTypes_PK PRIMARY KEY ( intVisitTypeID )
)

CREATE TABLE TVisits
(
	 intVisitID				INTEGER			NOT NULL
	,intPatientID			INTEGER			NOT NULL
	,dtmVisit				DATETIME		NOT NULL
	,intVisitTypeID			INTEGER			NOT NULL
	,intWithdrawReasonID	INTEGER			
	,CONSTRAINT TVisits_PK PRIMARY KEY ( intVisitID )
)

CREATE TABLE TRandomCodes
(
	 intRandomCodeID		INTEGER			NOT NULL
	,intRandomCode			INTEGER			NOT NULL
	,intStudyID				INTEGER			NOT NULL
	,strTreatment			VARCHAR(1)		NOT NULL
	,blnAvailable			VARCHAR(1)		NOT NULL
	,CONSTRAINT TRandomCodes_PK PRIMARY KEY ( intRandomCodeID )
)

CREATE TABLE TDrugKits
(
	 intDrugKitID			INTEGER			NOT NULL
	,intDrugKitNumber		INTEGER			NOT NULL
	,intSiteID				INTEGER			NOT NULL
	,strTreatment			VARCHAR(1)		NOT NULL
	,intVisitID				INTEGER
	,CONSTRAINT TDrugKits_PK PRIMARY KEY ( intDrugKitID )
)

CREATE TABLE TWithdrawReasons
(
	 intWithdrawReasonID	INTEGER			NOT NULL
	,strWithdrawDesc		VARCHAR(255)	NOT NULL
	,CONSTRAINT TWithdrawReasons_PK PRIMARY KEY ( intWithdrawReasonID )
)

CREATE TABLE TGenders
(
	 intGenderID			INTEGER			NOT NULL
	,strGender				VARCHAR(6)		NOT NULL
	,CONSTRAINT TGenders_PK PRIMARY KEY ( intGenderID )
)

CREATE TABLE TStates
(
	 intStateID			INTEGER			NOT NULL
	,strStateDesc		VARCHAR(20)		NOT NULL
	,CONSTRAINT TStates_PK PRIMARY KEY ( intStateID )
)



-- --------------------------------------------------------------------------------
--  Step #2 : Establish Referential Integrity
-- --------------------------------------------------------------------------------
--
-- #	Child				Parent					Column
-- -    -----               ------					------
-- 1	TSites				TStudies				intStudyID
-- 2	TSites				TStates					intStateID
-- 3	TPatients			TSites					intSiteID
-- 4	TPatients			TGenders				intGenderID
-- 5	TPatients			TRandomCodes			intRandomCodeID
-- 6	TVisits				TPatients				intPatientID
-- 7	TVisits				TVisitTypes				intVisitTypeID
-- 8	TVisits				TWithdrawReasons		intWithdrawReasonID
-- 9	TRandomCodes		TStudies				intStudyID
-- 10	TDrugKits			TSites					intSiteID
-- 11	TDrugKits			TVisits					intVisitID

-- 1
ALTER TABLE TSites ADD CONSTRAINT TSites_TStudies_FK
FOREIGN KEY ( intStudyID ) REFERENCES TStudies ( intStudyID )

-- 2 
ALTER TABLE TSites ADD CONSTRAINT TSites_TStates_FK
FOREIGN KEY ( intStateID ) REFERENCES TStates ( intStateID )

-- 3
ALTER TABLE TPatients ADD CONSTRAINT TPatients_TSites_FK
FOREIGN KEY ( intSiteID ) REFERENCES TSites ( intSiteID )

-- 4
ALTER TABLE TPatients ADD CONSTRAINT TPatients_TGenders_FK
FOREIGN KEY ( intGenderID ) REFERENCES TGenders ( intGenderID )

--5 
ALTER TABLE TPatients ADD CONSTRAINT TPatients_TRandomCodes_FK
FOREIGN KEY ( intRandomCodeID ) REFERENCES TRandomCodes ( intRandomCodeID )

-- 6
ALTER TABLE TVisits ADD CONSTRAINT TVisits_TPatients_FK
FOREIGN KEY ( intPatientID ) REFERENCES TPatients ( intPatientID )

-- 7
ALTER TABLE TVisits ADD CONSTRAINT TVisits_TVisitTypes_FK
FOREIGN KEY ( intVisitTypeID ) REFERENCES TVisitTypes ( intVisitTypeID )

-- 8
ALTER TABLE TVisits ADD CONSTRAINT TVisits_TWithdrawReasons_FK
FOREIGN KEY ( intWithdrawReasonID ) REFERENCES TWithdrawReasons ( intWithdrawReasonID )

-- 9
ALTER TABLE TRandomCodes ADD CONSTRAINT TRandomCodes_TStudies_FK
FOREIGN KEY ( intStudyID ) REFERENCES TStudies ( intStudyID )

-- 10
ALTER TABLE TDrugKits ADD CONSTRAINT TDrugKits_TSites_FK
FOREIGN KEY ( intSiteID ) REFERENCES TSites ( intSiteID )

-- 11
ALTER TABLE TDrugKits ADD CONSTRAINT TDrugKits_TVists_FK
FOREIGN KEY ( intVisitID ) REFERENCES TVisits ( intVisitID )

-- --------------------------------------------------------------------------------
--	Step #4 : Add Sample Data - INSERTS
-- --------------------------------------------------------------------------------

INSERT INTO TStudies (intStudyID, strStudyDesc)
VALUES				 (1, 'Study 12345')
					,(2, 'Study 54321')

INSERT INTO TVisitTypes (intVisitTypeID, strVisitDesc)
VALUES				 (1, 'Screening')
					,(2, 'Randomization')
					,(3, 'Withdrawal')

INSERT INTO TSites (intSiteID, intSiteNumber, intStudyID, strName, strAddress)
VALUES				 (1, 101, 1, 'Dr. Stan Heinrich', '123 E. Main St')
					,(2, 111, 1, 'Mercy Hospital', '3456 Elmhurst Rd.')
					,(3, 121, 1, 'St. Elizabeth Hospital', '976 Jackson Way')
					,(4, 501, 2, 'Dr. Robert Adler', '9087 W. Maple Ave.')
					,(5, 511, 2, 'Dr. Tim Schmitz', '4539 Helena Run')
					,(6, 521, 2, 'Dr. Lawrence Snell', '9201 NW. Washington Blvd.')

INSERT INTO TRandomCodes (intRandomCodeID, intRandomCode, intStudyID, strTreatment, blnAvailable)
VALUES				 (1, 1000, 1, 'A', 'T')
					,(2, 1001, 1, 'P', 'T')
					,(3, 1002, 1, 'A', 'T')
					,(4, 1003, 1, 'P', 'T')
					,(5, 1004, 1, 'P', 'T')
					,(6, 1005, 1, 'A', 'T')
					,(7, 1006, 1, 'A', 'T')
					,(8, 1007, 1, 'P', 'T')
					,(9, 1008, 1, 'A', 'T')
					,(10, 1009, 1, 'P', 'T')
					,(11, 1010, 1, 'P', 'T')
					,(12, 1011, 1, 'A', 'T')
					,(13, 1012, 1, 'P', 'T')
					,(14, 1013, 1, 'A', 'T')
					,(15, 1014, 1, 'A', 'T')
					,(16, 1015, 1, 'A', 'T')
					,(17, 1016, 1, 'P', 'T')
					,(18, 1017, 1, 'P', 'T')
					,(19, 1018, 1, 'A', 'T')
					,(20, 1019, 1, 'P', 'T')
					,(21, 5000, 2, 'A', 'T')
					,(22, 5001, 2, 'A', 'T')
					,(23, 5002, 2, 'A', 'T')
					,(24, 5003, 2, 'A', 'T')
					,(25, 5004, 2, 'A', 'T')
					,(26, 5005, 2, 'A', 'T')
					,(27, 5006, 2, 'A', 'T')
					,(28, 5007, 2, 'A', 'T')
					,(29, 5008, 2, 'A', 'T')
					,(30, 5009, 2, 'A', 'T')
					,(31, 5010, 2, 'P', 'T')
					,(32, 5011, 2, 'P', 'T')
					,(33, 5012, 2, 'P', 'T')
					,(34, 5013, 2, 'P', 'T')
					,(35, 5014, 2, 'P', 'T')
					,(36, 5015, 2, 'P', 'T')
					,(37, 5016, 2, 'P', 'T')
					,(38, 5017, 2, 'P', 'T')
					,(39, 5018, 2, 'P', 'T')
					,(40, 5019, 2, 'P', 'T')

INSERT INTO TDrugKits (intDrugKitID, intDrugKitNumber, intSiteID, strTreatment)
VALUES				 (1, 10000, 1, 'A')
					,(2, 10001, 1, 'A')
					,(3, 10002, 1, 'A')
					,(4, 10003, 1, 'P')
					,(5, 10004, 1, 'P')
					,(6, 10005, 1, 'P')
					,(7, 10006, 2, 'A')
					,(8, 10007, 2, 'A')
					,(9, 10008, 2, 'A')
					,(10, 10009, 2, 'P')
					,(11, 10010, 2, 'P')
					,(12, 10011, 2, 'P')
					,(13, 10012, 3, 'A')
					,(14, 10013, 3, 'A')
					,(15, 10014, 3, 'A')
					,(16, 10015, 3, 'P')
					,(17, 10016, 3, 'P')
					,(18, 10017, 3, 'P')
					,(19, 10018, 4, 'A')
					,(20, 10019, 4, 'A')
					,(21, 10020, 4, 'A')
					,(22, 10021, 4, 'P')
					,(23, 10022, 4, 'P')
					,(24, 10023, 4, 'P')
					,(25, 10024, 5, 'A')
					,(26, 10025, 5, 'A')
					,(27, 10026, 5, 'A')
					,(28, 10027, 5, 'P')
					,(29, 10028, 5, 'P')
					,(30, 10029, 5, 'P')
					,(31, 10030, 6, 'A')
					,(32, 10031, 6, 'A')
					,(33, 10032, 6, 'A')
					,(34, 10033, 6, 'P')
					,(35, 10034, 6, 'P')
					,(36, 10035, 6, 'P')
				
INSERT INTO TWithdrawReasons (intWithdrawReasonID, strWithdrawDesc)
VALUES				 (1, 'Patient withdrew consent')
					,(2, 'Adverse event')
					,(3, 'Health issue-related to study')
					,(4, 'health issue-unrelated to study')
					,(5, 'Personal reason')
					,(6, 'Completed the study')

INSERT INTO TGenders (intGenderID, strGender)
VALUES				 (1, 'Female')
					,(2, 'Male')

INSERT INTO TStates (intStateID, strStateDesc)
VALUES				 (1, 'Ohio')
					,(2, 'Kentucky')
					,(3, 'Indiana')
					,(4, 'New Jersey')
					,(5, 'Virginia')
					,(6, 'Georgia')
					,(6, 'Iowa')
									   
-- --------------------------------------------------------------------------------
--	Step #x : SELECT from Sample Data 
-- --------------------------------------------------------------------------------
