USE EC_IT143_DA;
GO

-- Add LastModifiedDate and LastModifiedBy if they do not already exist
IF COL_LENGTH('dbo.t_w3_schools_customers', 'LastModifiedDate') IS NULL
BEGIN
    ALTER TABLE dbo.t_w3_schools_customers
        ADD LastModifiedDate DATETIME2(0) NULL;
END;

IF COL_LENGTH('dbo.t_w3_schools_customers', 'LastModifiedBy') IS NULL
BEGIN
    ALTER TABLE dbo.t_w3_schools_customers
        ADD LastModifiedBy SYSNAME NULL;
END;
GO


USE EC_IT143_DA;
GO

/*
====================================================================================================
Object Name : dbo.trg_t_w3_schools_customers_AfterUpdate
Purpose     : Automatically records LastModifiedDate and LastModifiedBy whenever a row in
              dbo.t_w3_schools_customers is updated.
Notes       : Joins to inserted on CustomerID so multi-row updates are handled properly.
====================================================================================================
*/
CREATE OR ALTER TRIGGER dbo.trg_t_w3_schools_customers_AfterUpdate
ON dbo.t_w3_schools_customers
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Prevent recursive trigger firing when updating audit columns
    IF TRIGGER_NESTLEVEL() > 1
        RETURN;

    UPDATE tgt
    SET
          tgt.LastModifiedDate = SYSDATETIME()
        , tgt.LastModifiedBy   = SUSER_SNAME()
    FROM dbo.t_w3_schools_customers AS tgt
    INNER JOIN inserted AS i
        ON tgt.CustomerID = i.CustomerID;
END;
GO


USE EC_IT143_DA;
GO

-- Pick a sample row (e.g., CustomerID = 1) and update City to fire the trigger
UPDATE dbo.t_w3_schools_customers
SET City = City
WHERE CustomerID = 1;

-- Verify LastModifiedDate and LastModifiedBy were populated
SELECT TOP (5)
      CustomerID
    , ContactName
    , City
    , LastModifiedDate
    , LastModifiedBy
FROM dbo.t_w3_schools_customers
WHERE CustomerID = 1;
GO


