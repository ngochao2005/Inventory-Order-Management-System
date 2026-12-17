USE [InventoryManagementDB];
GO

/*
READ-ONLY SMOKE CHECKS
These queries are a starter verification checklist, not automated pass/fail tests.
Run them in a development/test database after executing scripts 01-08.
*/

-- 1. Confirm the six expected user tables exist.
SELECT
    COUNT(*) AS UserTableCount,
    CASE WHEN COUNT(*) = 6 THEN 'PASS' ELSE 'CHECK' END AS Result
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'dbo')
  AND name IN (N'CATEGORIES', N'CUSTOMERS', N'PRODUCTS',
               N'ORDERS', N'ORDER_DETAILS', N'STOCK_TRANSACTIONS');
GO

-- 2. Inspect sample row counts.
SELECT N'CATEGORIES' AS TableName, COUNT_BIG(*) AS RowCount FROM dbo.CATEGORIES
UNION ALL SELECT N'CUSTOMERS', COUNT_BIG(*) FROM dbo.CUSTOMERS
UNION ALL SELECT N'PRODUCTS', COUNT_BIG(*) FROM dbo.PRODUCTS
UNION ALL SELECT N'ORDERS', COUNT_BIG(*) FROM dbo.ORDERS
UNION ALL SELECT N'ORDER_DETAILS', COUNT_BIG(*) FROM dbo.ORDER_DETAILS
UNION ALL SELECT N'STOCK_TRANSACTIONS', COUNT_BIG(*) FROM dbo.STOCK_TRANSACTIONS;
GO

-- 3. Check for orphaned foreign-key references (all counts should be zero).
SELECT N'PRODUCTS without category' AS CheckName, COUNT_BIG(*) AS IssueCount
FROM dbo.PRODUCTS p LEFT JOIN dbo.CATEGORIES c ON c.CategoryID = p.CategoryID
WHERE c.CategoryID IS NULL
UNION ALL
SELECT N'ORDERS without customer', COUNT_BIG(*)
FROM dbo.ORDERS o LEFT JOIN dbo.CUSTOMERS c ON c.CustomerID = o.CustomerID
WHERE c.CustomerID IS NULL
UNION ALL
SELECT N'ORDER_DETAILS without order', COUNT_BIG(*)
FROM dbo.ORDER_DETAILS od LEFT JOIN dbo.ORDERS o ON o.OrderID = od.OrderID
WHERE o.OrderID IS NULL
UNION ALL
SELECT N'ORDER_DETAILS without product', COUNT_BIG(*)
FROM dbo.ORDER_DETAILS od LEFT JOIN dbo.PRODUCTS p ON p.ProductID = od.ProductID
WHERE p.ProductID IS NULL
UNION ALL
SELECT N'STOCK_TRANSACTIONS without product', COUNT_BIG(*)
FROM dbo.STOCK_TRANSACTIONS st LEFT JOIN dbo.PRODUCTS p ON p.ProductID = st.ProductID
WHERE p.ProductID IS NULL;
GO

-- 4. Verify the functions can be queried.
SELECT dbo.fn_GetCustomerRevenue(CustomerID) AS CustomerRevenue, CustomerID, FullName
FROM dbo.CUSTOMERS
ORDER BY CustomerID;
GO

SELECT * FROM dbo.fn_GetLowStockProducts(10);
GO

-- 5. Inspect the stored procedures, trigger, and indexes registered in the database.
SELECT name, type_desc
FROM sys.objects
WHERE name IN (N'sp_CancelOrder', N'sp_CreateOrder', N'sp_CreateOrder_Multiple',
               N'sp_GetOrderDetails', N'sp_GetProducts', N'sp_UpdateOrderStatus',
               N'trg_Products_StockHistory')
ORDER BY type_desc, name;
GO

SELECT name, object_id
FROM sys.indexes
WHERE object_id IN (OBJECT_ID(N'dbo.ORDER_DETAILS'),
                    OBJECT_ID(N'dbo.ORDERS'),
                    OBJECT_ID(N'dbo.PRODUCTS'))
  AND name IN (N'IX_ORDER_DETAILS_ProductID', N'IX_ORDERS_CustomerID',
               N'IX_ORDERS_OrderDate', N'IX_PRODUCTS_CategoryID')
ORDER BY name;
GO
