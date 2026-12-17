USE [InventoryManagementDB];
GO

/*
Execution assumption: run once on a freshly created database.
Each row is also guarded by primary key so rerunning this script does
not insert duplicate sample rows. Existing differing rows are not updated.
*/

SET IDENTITY_INSERT [dbo].[CATEGORIES] ON;

IF NOT EXISTS (SELECT 1 FROM [dbo].[CATEGORIES] WHERE [CategoryID] = 2)
BEGIN
    INSERT [dbo].[CATEGORIES] ([CategoryID], [CategoryName]) VALUES (2, N'Accessories');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[CATEGORIES] WHERE [CategoryID] = 1)
BEGIN
    INSERT [dbo].[CATEGORIES] ([CategoryID], [CategoryName]) VALUES (1, N'Electronics');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[CATEGORIES] WHERE [CategoryID] = 3)
BEGIN
    INSERT [dbo].[CATEGORIES] ([CategoryID], [CategoryName]) VALUES (3, N'Office Equipment');
END;

SET IDENTITY_INSERT [dbo].[CATEGORIES] OFF;
GO

SET IDENTITY_INSERT [dbo].[CUSTOMERS] ON;

IF NOT EXISTS (SELECT 1 FROM [dbo].[CUSTOMERS] WHERE [CustomerID] = 1)
BEGIN
    INSERT [dbo].[CUSTOMERS] ([CustomerID], [FullName], [Email], [Phone]) VALUES (1, N'Nguyen Van An', N'an@gmail.com', N'0901111111');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[CUSTOMERS] WHERE [CustomerID] = 2)
BEGIN
    INSERT [dbo].[CUSTOMERS] ([CustomerID], [FullName], [Email], [Phone]) VALUES (2, N'Tran Thi Binh', N'binh@gmail.com', N'0902222222');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[CUSTOMERS] WHERE [CustomerID] = 3)
BEGIN
    INSERT [dbo].[CUSTOMERS] ([CustomerID], [FullName], [Email], [Phone]) VALUES (3, N'Le Van Cuong', N'cuong@gmail.com', N'0903333333');
END;

SET IDENTITY_INSERT [dbo].[CUSTOMERS] OFF;
GO

SET IDENTITY_INSERT [dbo].[PRODUCTS] ON;

IF NOT EXISTS (SELECT 1 FROM [dbo].[PRODUCTS] WHERE [ProductID] = 1)
BEGIN
    INSERT [dbo].[PRODUCTS] ([ProductID], [ProductName], [CategoryID], [Price], [StockQuantity]) VALUES (1, N'Laptop Dell Updated', 1, CAST(15000000.00 AS Decimal(10, 2)), 22);
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[PRODUCTS] WHERE [ProductID] = 2)
BEGIN
    INSERT [dbo].[PRODUCTS] ([ProductID], [ProductName], [CategoryID], [Price], [StockQuantity]) VALUES (2, N'Monitor Samsung', 1, CAST(3500000.00 AS Decimal(10, 2)), 15);
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[PRODUCTS] WHERE [ProductID] = 3)
BEGIN
    INSERT [dbo].[PRODUCTS] ([ProductID], [ProductName], [CategoryID], [Price], [StockQuantity]) VALUES (3, N'Keyboard Logitech', 2, CAST(850000.00 AS Decimal(10, 2)), 50);
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[PRODUCTS] WHERE [ProductID] = 4)
BEGIN
    INSERT [dbo].[PRODUCTS] ([ProductID], [ProductName], [CategoryID], [Price], [StockQuantity]) VALUES (4, N'Mouse Logitech', 2, CAST(250000.00 AS Decimal(10, 2)), 60);
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[PRODUCTS] WHERE [ProductID] = 5)
BEGIN
    INSERT [dbo].[PRODUCTS] ([ProductID], [ProductName], [CategoryID], [Price], [StockQuantity]) VALUES (5, N'Office Chair', 3, CAST(2200000.00 AS Decimal(10, 2)), 10);
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[PRODUCTS] WHERE [ProductID] = 6)
BEGIN
    INSERT [dbo].[PRODUCTS] ([ProductID], [ProductName], [CategoryID], [Price], [StockQuantity]) VALUES (6, N'Headset Sony', 1, CAST(650000.00 AS Decimal(10, 2)), 30);
END;

SET IDENTITY_INSERT [dbo].[PRODUCTS] OFF;
GO

SET IDENTITY_INSERT [dbo].[ORDERS] ON;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDERS] WHERE [OrderID] = 1)
BEGIN
    INSERT [dbo].[ORDERS] ([OrderID], [CustomerID], [OrderDate], [TotalAmount], [Status]) VALUES (1, 1, CAST(N'2026-12-17T15:52:55.1237706' AS DateTime2), CAST(1950000.00 AS Decimal(12, 2)), N'CONFIRMED');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDERS] WHERE [OrderID] = 2)
BEGIN
    INSERT [dbo].[ORDERS] ([OrderID], [CustomerID], [OrderDate], [TotalAmount], [Status]) VALUES (2, 2, CAST(N'2026-12-17T15:52:55.1237706' AS DateTime2), CAST(4350000.00 AS Decimal(12, 2)), N'COMPLETED');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDERS] WHERE [OrderID] = 3)
BEGIN
    INSERT [dbo].[ORDERS] ([OrderID], [CustomerID], [OrderDate], [TotalAmount], [Status]) VALUES (3, 3, CAST(N'2026-12-17T15:52:55.1237706' AS DateTime2), CAST(1800000.00 AS Decimal(12, 2)), N'COMPLETED');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDERS] WHERE [OrderID] = 4)
BEGIN
    INSERT [dbo].[ORDERS] ([OrderID], [CustomerID], [OrderDate], [TotalAmount], [Status]) VALUES (4, 1, CAST(N'2026-12-17T17:12:01.2458750' AS DateTime2), CAST(30000000.00 AS Decimal(12, 2)), N'PENDING');
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDERS] WHERE [OrderID] = 5)
BEGIN
    INSERT [dbo].[ORDERS] ([OrderID], [CustomerID], [OrderDate], [TotalAmount], [Status]) VALUES (5, 1, CAST(N'2026-12-17T18:45:28.7845871' AS DateTime2), CAST(16150000.00 AS Decimal(12, 2)), N'CANCELLED');
END;

SET IDENTITY_INSERT [dbo].[ORDERS] OFF;
GO

SET IDENTITY_INSERT [dbo].[ORDER_DETAILS] ON;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 1)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (1, 1, 3, 2, CAST(850000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 2)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (2, 1, 4, 1, CAST(250000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 3)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (3, 2, 2, 1, CAST(3500000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 4)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (4, 2, 3, 1, CAST(850000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 5)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (5, 3, 6, 2, CAST(650000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 6)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (6, 3, 4, 2, CAST(250000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 8)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (8, 4, 1, 2, CAST(15000000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 9)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (9, 5, 1, 1, CAST(15000000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 10)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (10, 5, 4, 2, CAST(250000.00 AS Decimal(10, 2)));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[ORDER_DETAILS] WHERE [OrderDetailID] = 11)
BEGIN
    INSERT [dbo].[ORDER_DETAILS] ([OrderDetailID], [OrderID], [ProductID], [Quantity], [UnitPrice]) VALUES (11, 5, 6, 1, CAST(650000.00 AS Decimal(10, 2)));
END;

SET IDENTITY_INSERT [dbo].[ORDER_DETAILS] OFF;
GO

SET IDENTITY_INSERT [dbo].[STOCK_TRANSACTIONS] ON;

IF NOT EXISTS (SELECT 1 FROM [dbo].[STOCK_TRANSACTIONS] WHERE [StockTransactionID] = 1)
BEGIN
    INSERT [dbo].[STOCK_TRANSACTIONS] ([StockTransactionID], [ProductID], [ChangeQuantity], [StockBefore], [StockAfter], [TransactionType], [CreatedAt]) VALUES (1, 1, -1, 18, 17, N'STOCK_OUT', CAST(N'2026-12-17T19:46:48.1477400' AS DateTime2));
END;

IF NOT EXISTS (SELECT 1 FROM [dbo].[STOCK_TRANSACTIONS] WHERE [StockTransactionID] = 2)
BEGIN
    INSERT [dbo].[STOCK_TRANSACTIONS] ([StockTransactionID], [ProductID], [ChangeQuantity], [StockBefore], [StockAfter], [TransactionType], [CreatedAt]) VALUES (2, 1, 5, 17, 22, N'STOCK_IN', CAST(N'2026-12-17T19:48:00.9423315' AS DateTime2));
END;

SET IDENTITY_INSERT [dbo].[STOCK_TRANSACTIONS] OFF;
GO
