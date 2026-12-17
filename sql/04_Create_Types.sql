USE [InventoryManagementDB];
GO

IF TYPE_ID(N'dbo.OrderItemType') IS NULL
BEGIN
    EXEC(N'CREATE TYPE [dbo].[OrderItemType] AS TABLE(
	[ProductID] [int] NOT NULL,
	[Quantity] [int] NOT NULL,
	PRIMARY KEY CLUSTERED 
(
	[ProductID] ASC
)WITH (IGNORE_DUP_KEY = OFF),
	CHECK (([Quantity]>(0)))
)');
END;
GO
