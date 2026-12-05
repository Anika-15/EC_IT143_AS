USE EC_IT143_DA;
GO

/*
====================================================================================================
Object Name : dbo.udf_GetFirstName
Purpose     : Returns the first name portion from a full contact name string.
Notes       : Uses LTRIM/RTRIM and CHARINDEX(' ', ...) so single-word or NULL values do not fail.
====================================================================================================
*/
CREATE OR ALTER FUNCTION dbo.udf_GetFirstName
(
    @FullName VARCHAR(100)
)
RETURNS VARCHAR(100)
AS
BEGIN
    DECLARE @Trimmed  VARCHAR(100) = LTRIM(RTRIM(@FullName));
    DECLARE @SpacePos INT          = CHARINDEX(' ', @Trimmed);
    DECLARE @Result   VARCHAR(100);

    IF @Trimmed IS NULL OR @Trimmed = ''
        SET @Result = NULL;
    ELSE IF @SpacePos = 0
        SET @Result = @Trimmed;
    ELSE
        SET @Result = LEFT(@Trimmed, @SpacePos - 1);

    RETURN @Result;
END;
GO


USE EC_IT143_DA;
GO

/*
====================================================================================================
Object Name : dbo.udf_GetLastName
Purpose     : Returns the last name portion from a full contact name string.
Notes       : Finds the last space using REVERSE + CHARINDEX so names with middle initials/names work.
====================================================================================================
*/
CREATE OR ALTER FUNCTION dbo.udf_GetLastName
(
    @FullName VARCHAR(100)
)
RETURNS VARCHAR(100)
AS
BEGIN
    DECLARE @Trimmed     VARCHAR(100) = LTRIM(RTRIM(@FullName));
    DECLARE @Reversed    VARCHAR(100) = REVERSE(@Trimmed);
    DECLARE @RevSpacePos INT          = CHARINDEX(' ', @Reversed);
    DECLARE @Result      VARCHAR(100);

    IF @Trimmed IS NULL OR @Trimmed = ''
        SET @Result = NULL;
    ELSE IF @RevSpacePos = 0
        SET @Result = @Trimmed;
    ELSE
        SET @Result = REVERSE(LEFT(@Reversed, @RevSpacePos - 1));

    RETURN @Result;
END;
GO


USE EC_IT143_DA;
GO

-- Compare UDF results side-by-side with ad hoc expressions
SELECT TOP (15)
      CustomerID
    , ContactName
    , dbo.udf_GetFirstName(ContactName) AS FirstName_UDF
    , dbo.udf_GetLastName(ContactName)  AS LastName_UDF
FROM dbo.t_w3_schools_customers;

-- "0 results expected" test: any row where UDF output differs from expected logic would show up here
WITH cte_Compare AS
(
    SELECT
          CustomerID
        , ContactName
        , dbo.udf_GetFirstName(ContactName) AS udf_FirstName
        , CASE
              WHEN NULLIF(LTRIM(RTRIM(ContactName)), '') IS NULL THEN NULL
              WHEN CHARINDEX(' ', LTRIM(RTRIM(ContactName))) = 0 THEN LTRIM(RTRIM(ContactName))
              ELSE LEFT(LTRIM(RTRIM(ContactName)), CHARINDEX(' ', LTRIM(RTRIM(ContactName))) - 1)
          END AS expected_FirstName
    FROM dbo.t_w3_schools_customers
)
SELECT *
FROM cte_Compare
WHERE ISNULL(udf_FirstName, '') <> ISNULL(expected_FirstName, '');
GO


