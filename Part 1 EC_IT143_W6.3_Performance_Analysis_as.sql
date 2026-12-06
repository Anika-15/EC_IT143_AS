USE AdventureWorks2022; -- Change to AdventureWorks if your database is named AdventureWorks
GO

-- Query 1: Filter on a character column in Sales.SalesOrderHeader
SELECT
      SalesOrderID
    , OrderDate
    , PurchaseOrderNumber
    , AccountNumber
    , TotalDue
FROM Sales.SalesOrderHeader
WHERE PurchaseOrderNumber = N'PO18009186470';
GO