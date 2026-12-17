USE [InventoryManagementDB];
GO

/*
TEST TEMPLATE - NO SOURCE TEST CASES WERE PRESENT IN THE EXPORT.
These are read-only smoke-check templates and have not been executed.
Review and run manually in an appropriate test environment.
*/

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT COUNT(*) AS TableCountCheck
    FROM sys.tables
    WHERE is_ms_shipped = 0;

    SELECT COUNT(*) AS CategoryCount FROM [dbo].[CATEGORIES];
    SELECT COUNT(*) AS CustomerCount FROM [dbo].[CUSTOMERS];
    SELECT COUNT(*) AS ProductCount FROM [dbo].[PRODUCTS];
    SELECT COUNT(*) AS OrderCount FROM [dbo].[ORDERS];
    SELECT COUNT(*) AS OrderDetailCount FROM [dbo].[ORDER_DETAILS];
    SELECT COUNT(*) AS StockTransactionCount FROM [dbo].[STOCK_TRANSACTIONS];

    SELECT * FROM [dbo].[fn_GetLowStockProducts](10);

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
