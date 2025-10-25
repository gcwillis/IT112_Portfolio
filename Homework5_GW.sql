-- --------------------------------------------------------------------------------
-- Name: Grant Willis
-- Class: IT-112
-- Abstract: Homework 5
-- --------------------------------------------------------------------------------

-- --------------------------------------------------------------------------------
-- Options
-- --------------------------------------------------------------------------------
USE dbSQL1;     -- Get out of the master database
SET NOCOUNT ON; -- Report only errors
-- --------------------------------------------------------------------------------
-- Drop Tables
-- --------------------------------------------------------------------------------
IF OBJECT_ID('TTeamPlayers')		IS NOT NULL DROP TABLE TTeamPlayers
IF OBJECT_ID('TPlayers')			IS NOT NULL DROP TABLE TPlayers
IF OBJECT_ID('TTeams')				IS NOT NULL DROP TABLE TTeams
IF OBJECT_ID('Z_TTeamPlayers')		IS NOT NULL DROP TABLE Z_TTeamPlayers
IF OBJECT_ID('Z_TPlayers')			IS NOT NULL DROP TABLE Z_TPlayers
IF OBJECT_ID('Z_TTeams')			IS NOT NULL DROP TABLE Z_TTeams

-- --------------------------------------------------------------------------------
-- Step #1.1: Create Tables
-- --------------------------------------------------------------------------------
CREATE TABLE TTeams
(
	 intTeamID				INTEGER	IDENTITY	NOT NULL
	,strTeam				VARCHAR(50)			NOT NULL
	,strMascot				VARCHAR(50)			NOT NULL
	,strModified_Reason		VARCHAR(1000) -- Step 1 add reason column
	,CONSTRAINT TTeams_PK PRIMARY KEY ( intTeamID )
)

CREATE TABLE TPlayers
(
	 intPlayerID			INTEGER IDENTITY	NOT NULL
	,strFirstName			VARCHAR(50)			NOT NULL
	,strLastName			VARCHAR(50)			NOT NULL
	,strModified_Reason		VARCHAR(1000) -- Step 1 add reason column
	,CONSTRAINT TPlayers_PK PRIMARY KEY ( intPlayerID )
)

CREATE TABLE TTeamPlayers
(
	 intTeamPlayerID		INTEGER IDENTITY	NOT NULL
	,intTeamID				INTEGER				NOT NULL
	,intPlayerID			INTEGER				NOT NULL
	,strModified_Reason		VARCHAR(1000) -- Step 1 add reason column
	,CONSTRAINT PlayerTeam_UQ UNIQUE ( intTeamID, intPlayerID )
	,CONSTRAINT TTeamPlayers_PK PRIMARY KEY ( intTeamPlayerID )
)

-- --------------------------------------------------------------------------------
-- Create Audit Tables
-- --------------------------------------------------------------------------------

CREATE TABLE Z_TTeams
(
	 intTeamAuditID			INTEGER IDENTITY	NOT NULL
	,intTeamID				INTEGER				NOT NULL
	,strTeam				VARCHAR(50)			NOT NULL
	,strMascot				VARCHAR(50)			NOT NULL
	,UpdatedBy				VARCHAR(128)		NOT NULL
	,UpdatedOn				DATETIME			NOT NULL
	,strAction				VARCHAR(1)			NOT NULL
	,strModified_Reason		VARCHAR(1000)
	,CONSTRAINT Z_TTeams_PK PRIMARY KEY ( intTeamAuditID )
)

CREATE TABLE Z_TPlayers
(
	 intPlayerAuditID		INTEGER IDENTITY	NOT NULL
	,intPlayerID			INTEGER				NOT NULL
	,strFirstName			VARCHAR(50)			NOT NULL
	,strLastName			VARCHAR(50)			NOT NULL
	,UpdatedBy				VARCHAR(128)		NOT NULL
	,UpdatedOn				DATETIME			NOT NULL
	,strAction				VARCHAR(1)			NOT NULL
	,strModified_Reason		VARCHAR(1000)
	,CONSTRAINT Z_TPlayers_PK PRIMARY KEY ( intPlayerAuditID )
)

CREATE TABLE Z_TTeamPlayers
(
	 intTeamPlayerAuditID	INTEGER IDENTITY	NOT NULL
	,intTeamPlayerID		INTEGER				NOT NULL
	,intTeamID				INTEGER				NOT NULL
	,intPlayerID			INTEGER				NOT NULL
	,UpdatedBy				VARCHAR(128)		NOT NULL
	,UpdatedOn				DATETIME			NOT NULL
	,strAction				VARCHAR(1)			NOT NULL
	,strModified_Reason		VARCHAR(1000)
	,CONSTRAINT Z_TTeamPlayers_PK PRIMARY KEY ( intTeamPlayerAuditID )
)

-- --------------------------------------------------------------------------------
-- Create Triggers
-- --------------------------------------------------------------------------------

GO

CREATE TRIGGER tblTriggerAuditRecordTeams ON TTeams
AFTER UPDATE, INSERT, DELETE
AS

	DECLARE @Now DATETIME
	DECLARE @Modified_Reason VARCHAR(1000)
	DECLARE @Action VARCHAR (1)
	SET @Action = ''

	BEGIN
	IF (SELECT COUNT(*) FROM INSERTED) > 0
		IF (SELECT COUNT(*) FROM DELETED) > 0
			SET @Action = 'U'
		ELSE
			SET @Action = 'I'
	ELSE
		SET @Action = 'D'
	END

	SET @Now = GETDATE()

	IF (@Action = 'I')
		BEGIN
			INSERT INTO Z_TTeams (intTeamID, strTeam, strMascot, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
			SELECT I.intTeamID, I.strTeam, I.strMascot, SUSER_SNAME(), GETDATE(), @Action, I.strModified_Reason
			FROM inserted I
				INNER JOIN TTeams T ON T.intTeamID = I.intTeamID
			
		END

	ELSE
		IF (@Action = 'D')
			BEGIN
				INSERT INTO Z_TTeams (intTeamID, strTeam, strMascot, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
				SELECT D.intTeamID, D.strTeam, D.strMascot, SUSER_SNAME(), GETDATE(), @Action, ''
				FROM deleted D
			END
		ELSE
			BEGIN
				IF EXISTS (SELECT TOP 1 I.strModified_Reason FROM inserted I, TTeams T WHERE I.intTeamID = T.intTeamID
															AND I.strModified_Reason <> '')
					BEGIN
						INSERT INTO Z_TTeams (intTeamID, strTeam, strMascot, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
						SELECT I.intTeamID, I.strTeam, I.strMascot, SUSER_SNAME(), GETDATE(), @Action, I.strModified_Reason
						FROM TTeams T
							INNER JOIN inserted I on T.intTeamID = I.intTeamID
						UPDATE TTeams SET strModified_Reason = NULL
						WHERE intTeamID IN (SELECT TOP 1 intTeamID FROM inserted)

					END

				ELSE
					BEGIN
						PRINT 'Error and rolled back, enter modfied reason'
						ROLLBACK
					END
			END

GO 

GO

CREATE TRIGGER tblTriggerAuditRecordPlayers ON TPlayers
AFTER UPDATE, INSERT, DELETE
AS

	DECLARE @Now DATETIME
	DECLARE @Modified_Reason VARCHAR(1000)
	DECLARE @Action VARCHAR (1)
	SET @Action = ''

	BEGIN
	IF (SELECT COUNT(*) FROM INSERTED) > 0
		IF (SELECT COUNT(*) FROM DELETED) > 0
			SET @Action = 'U'
		ELSE
			SET @Action = 'I'
	ELSE
		SET @Action = 'D'
	END

	SET @Now = GETDATE()

	IF (@Action = 'I')
		BEGIN
			INSERT INTO Z_TPlayers (intPlayerID, strFirstName, strLastName, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
			SELECT I.intPlayerID, I.strFirstName, I.strLastName, SUSER_SNAME(), GETDATE(), @Action, I.strModified_Reason
			FROM inserted I
				INNER JOIN TPlayers T ON T.intPlayerID = I.intPlayerID
			
		END

	ELSE
		IF (@Action = 'D')
			BEGIN
				INSERT INTO Z_TPlayers (intPlayerID, strFirstName, strLastName, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
				SELECT D.intPlayerID, D.strFirstName, D.strLastName, SUSER_SNAME(), GETDATE(), @Action, ''
				FROM deleted D
			END
		ELSE
			BEGIN
				IF EXISTS (SELECT TOP 1 I.strModified_Reason FROM inserted I, TPlayers T WHERE I.intPlayerID = T.intPlayerID
															AND I.strModified_Reason <> '')
					BEGIN
						INSERT INTO Z_TPlayers (intPlayerID, strFirstName, strLastName, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
						SELECT I.intPlayerID, I.strFirstName, I.strLastName, SUSER_SNAME(), GETDATE(), @Action, I.strModified_Reason
						FROM TPlayers T
							INNER JOIN inserted I on T.intPlayerID = I.intPlayerID
						UPDATE TPlayers SET strModified_Reason = NULL
						WHERE intPlayerID IN (SELECT TOP 1 intPlayerID FROM inserted)

					END

				ELSE
					BEGIN
						PRINT 'Error and rolled back, enter modfied reason'
						ROLLBACK
					END
			END

GO 

GO

CREATE TRIGGER tblTriggerAuditRecordTeamPlayers ON TTeamPlayers
AFTER UPDATE, INSERT, DELETE
AS

	DECLARE @Now DATETIME
	DECLARE @Modified_Reason VARCHAR(1000)
	DECLARE @Action VARCHAR (1)
	SET @Action = ''

	BEGIN
	IF (SELECT COUNT(*) FROM INSERTED) > 0
		IF (SELECT COUNT(*) FROM DELETED) > 0
			SET @Action = 'U'
		ELSE
			SET @Action = 'I'
	ELSE
		SET @Action = 'D'
	END

	SET @Now = GETDATE()

	IF (@Action = 'I')
		BEGIN
			INSERT INTO Z_TTeamPlayers (intTeamPlayerID, intPlayerID, intTeamID, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
			SELECT I.intTeamPlayerID, I.intPlayerID, I.intTeamID, SUSER_SNAME(), GETDATE(), @Action, I.strModified_Reason
			FROM inserted I
				INNER JOIN TTeamPlayers T ON T.intTeamPlayerID = I.intTeamPlayerID
			
		END

	ELSE
		IF (@Action = 'D')
			BEGIN
				INSERT INTO Z_TTeamPlayers (intTeamPlayerID, intPlayerID, intTeamID, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
				SELECT D.intTeamPlayerID, D.intPlayerID, D.intTeamID, SUSER_SNAME(), GETDATE(), @Action, ''
				FROM deleted D
			END
		ELSE
			BEGIN
				IF EXISTS (SELECT TOP 1 I.strModified_Reason FROM inserted I, TTeamPlayers T WHERE I.intTeamPlayerID = T.intTeamPlayerID
															AND I.strModified_Reason <> '')
					BEGIN
						INSERT INTO Z_TTeamPlayers (intTeamPlayerID, intPlayerID, intTeamID, UpdatedBy, UpdatedOn, strAction, strModified_Reason)
						SELECT I.intTeamPlayerID, I.intPlayerID, I.intTeamID, SUSER_SNAME(), GETDATE(), @Action, I.strModified_Reason
						FROM TTeamPlayers T
							INNER JOIN inserted I on T.intTeamPlayerID = I.intTeamPlayerID
						UPDATE TTeamPlayers SET strModified_Reason = NULL
						WHERE intTeamPlayerID IN (SELECT TOP 1 intTeamPlayerID FROM inserted)

					END

				ELSE
					BEGIN
						PRINT 'Error and rolled back, enter modfied reason'
						ROLLBACK
					END
			END

GO 


 		
-- --------------------------------------------------------------------------------
-- Step #1.2: Identify and Create Foreign Keys
-- --------------------------------------------------------------------------------
--
-- #	Child								Parent						Column(s)
-- -	-----								------						---------
-- 1	TTeamPlayers						TTeams						intTeamID
-- 2	TTeamPlayers						TPlayers					intPlayerID

-- 1
ALTER TABLE TTeamPlayers ADD CONSTRAINT TTeamPlayers_TTeams_FK
FOREIGN KEY ( intTeamID ) REFERENCES TTeams ( intTeamID )

-- 2
ALTER TABLE TTeamPlayers ADD CONSTRAINT TTeamPlayers_TPlayers_FK
FOREIGN KEY ( intPlayerID ) REFERENCES TPlayers ( intPlayerID )

-- --------------------------------------------------------------------------------
-- Step #1.3: Add at least 3 teams
-- --------------------------------------------------------------------------------
INSERT INTO TTeams ( strTeam, strMascot )
VALUES	 ( 'Reds', 'Mr. Red' )
		,( 'Bengals', 'Bengal Tiger' )
		,( 'Duke', 'Blue Devils' )
		
-- --------------------------------------------------------------------------------
-- Step #1.4: Add at least 3 players
-- --------------------------------------------------------------------------------
INSERT INTO TPlayers ( strFirstName, strLastName )
VALUES	 ( 'Joey', 'Votto' )
		,( 'Joe', 'Morgn' )
		,( 'Christian', 'Laettner' )
		,( 'Andy', 'Dalton' )
		
-- --------------------------------------------------------------------------------
-- Step #1.5: Add at at least 6 team/player assignments
-- --------------------------------------------------------------------------------
INSERT INTO TTeamPlayers ( intTeamID, intPlayerID )
VALUES	 ( 1, 1 )
		,( 1, 2 )
		,( 2, 4 )
		,( 3, 3 )

-- Update and delete statements

--DELETE FROM TTeamPlayers
--WHERE intTeamID = 1
--SELECT * FROM TTeamPlayers
--SELECT * FROM Z_TTeamPlayers

--UPDATE TTeamPlayers
--SET strModified_Reason = 'test'
--WHERE intPlayerID = 2
--SELECT * FROM TTeamPlayers
--SELECT * FROM Z_TTeamPlayers

--DELETE FROM TTeams
--WHERE intTeamID = 1
--SELECT * FROM TTeams
--SELECT * FROM Z_TTeams

--UPDATE TTeams
--SET strModified_Reason = 'test'
--WHERE intTeamID = 2
--SELECT * FROM TTeams
--SELECT * FROM Z_TTeams

--DELETE FROM TPlayers
--WHERE intPlayerID = 2
--SELECT * FROM TPlayers
--SELECT * FROM Z_TPlayers

--UPDATE TPlayers
--SET strModified_Reason = 'test'
--WHERE intPlayerID = 1
--SELECT * FROM TPlayers
--SELECT * FROM Z_TPlayers

