USE AdventureWorks2022; -- Change to AdventureWorks if your database is named AdventureWorks
GO

-- Query 2: Filter on a character column in Person.Address
SELECT
      AddressID
    , AddressLine1
    , City
    , PostalCode
FROM Person.Address
WHERE PostalCode = N'98052';
GO