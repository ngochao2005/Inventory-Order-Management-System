USE [InventoryManagementDB];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER NONCLUSTERED INDEX [IX_PRODUCTS_CategoryID] ON [dbo].[PRODUCTS]
(
	[CategoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[ORDERS] ADD  CONSTRAINT [DF_ORDERS_DATE]  DEFAULT (sysdatetime()) FOR [OrderDate]
GO
ALTER TABLE [dbo].[ORDERS] ADD  CONSTRAINT [DF_ORDERS_TOTAL]  DEFAULT ((0)) FOR [TotalAmount]
GO
ALTER TABLE [dbo].[ORDERS] ADD  CONSTRAINT [DF_ORDERS_STATUS]  DEFAULT ('PENDING') FOR [Status]
GO
ALTER TABLE [dbo].[PRODUCTS] ADD  CONSTRAINT [DF_PRODUCTS_STOCK]  DEFAULT ((0)) FOR [StockQuantity]
GO
ALTER TABLE [dbo].[STOCK_TRANSACTIONS] ADD  CONSTRAINT [DF_STOCK_TRANSACTIONS_DATE]  DEFAULT (sysdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[ORDER_DETAILS]  WITH CHECK ADD  CONSTRAINT [FK_ORDER_DETAILS_ORDERS] FOREIGN KEY([OrderID])
REFERENCES [dbo].[ORDERS] ([OrderID])
GO
ALTER TABLE [dbo].[ORDER_DETAILS] CHECK CONSTRAINT [FK_ORDER_DETAILS_ORDERS]
GO
ALTER TABLE [dbo].[ORDER_DETAILS]  WITH CHECK ADD  CONSTRAINT [FK_ORDER_DETAILS_PRODUCTS] FOREIGN KEY([ProductID])
REFERENCES [dbo].[PRODUCTS] ([ProductID])
GO
ALTER TABLE [dbo].[ORDER_DETAILS] CHECK CONSTRAINT [FK_ORDER_DETAILS_PRODUCTS]
GO
ALTER TABLE [dbo].[ORDERS]  WITH CHECK ADD  CONSTRAINT [FK_ORDERS_CUSTOMERS] FOREIGN KEY([CustomerID])
REFERENCES [dbo].[CUSTOMERS] ([CustomerID])
GO
ALTER TABLE [dbo].[ORDERS] CHECK CONSTRAINT [FK_ORDERS_CUSTOMERS]
GO
ALTER TABLE [dbo].[PRODUCTS]  WITH CHECK ADD  CONSTRAINT [FK_PRODUCTS_CATEGORIES] FOREIGN KEY([CategoryID])
REFERENCES [dbo].[CATEGORIES] ([CategoryID])
GO
ALTER TABLE [dbo].[PRODUCTS] CHECK CONSTRAINT [FK_PRODUCTS_CATEGORIES]
GO
ALTER TABLE [dbo].[STOCK_TRANSACTIONS]  WITH CHECK ADD  CONSTRAINT [FK_STOCK_TRANSACTIONS_PRODUCTS] FOREIGN KEY([ProductID])
REFERENCES [dbo].[PRODUCTS] ([ProductID])
GO
ALTER TABLE [dbo].[STOCK_TRANSACTIONS] CHECK CONSTRAINT [FK_STOCK_TRANSACTIONS_PRODUCTS]
GO
ALTER TABLE [dbo].[ORDER_DETAILS]  WITH CHECK ADD  CONSTRAINT [CK_ORDER_DETAILS_PRICE] CHECK  (([UnitPrice]>(0)))
GO
ALTER TABLE [dbo].[ORDER_DETAILS] CHECK CONSTRAINT [CK_ORDER_DETAILS_PRICE]
GO
ALTER TABLE [dbo].[ORDER_DETAILS]  WITH CHECK ADD  CONSTRAINT [CK_ORDER_DETAILS_QUANTITY] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[ORDER_DETAILS] CHECK CONSTRAINT [CK_ORDER_DETAILS_QUANTITY]
GO
ALTER TABLE [dbo].[ORDERS]  WITH CHECK ADD  CONSTRAINT [CK_ORDERS_STATUS] CHECK  (([Status]='COMPLETED' OR [Status]='CANCELLED' OR [Status]='CONFIRMED' OR [Status]='PENDING'))
GO
ALTER TABLE [dbo].[ORDERS] CHECK CONSTRAINT [CK_ORDERS_STATUS]
GO
ALTER TABLE [dbo].[ORDERS]  WITH CHECK ADD  CONSTRAINT [CK_ORDERS_TOTAL] CHECK  (([TotalAmount]>=(0)))
GO
ALTER TABLE [dbo].[ORDERS] CHECK CONSTRAINT [CK_ORDERS_TOTAL]
GO
ALTER TABLE [dbo].[PRODUCTS]  WITH CHECK ADD  CONSTRAINT [CK_PRODUCTS_PRICE] CHECK  (([Price]>(0)))
GO
ALTER TABLE [dbo].[PRODUCTS] CHECK CONSTRAINT [CK_PRODUCTS_PRICE]
GO
ALTER TABLE [dbo].[PRODUCTS]  WITH CHECK ADD  CONSTRAINT [CK_PRODUCTS_STOCK] CHECK  (([StockQuantity]>=(0)))
GO
ALTER TABLE [dbo].[PRODUCTS] CHECK CONSTRAINT [CK_PRODUCTS_STOCK]
GO
ALTER TABLE [dbo].[STOCK_TRANSACTIONS]  WITH CHECK ADD  CONSTRAINT [CK_STOCK_TRANSACTIONS_CHANGE] CHECK  (([ChangeQuantity]<>(0)))
GO
ALTER TABLE [dbo].[STOCK_TRANSACTIONS] CHECK CONSTRAINT [CK_STOCK_TRANSACTIONS_CHANGE]
GO
ALTER TABLE [dbo].[STOCK_TRANSACTIONS]  WITH CHECK ADD  CONSTRAINT [CK_STOCK_TRANSACTIONS_TYPE] CHECK  (([TransactionType]='STOCK_OUT' OR [TransactionType]='STOCK_IN'))
GO
ALTER TABLE [dbo].[STOCK_TRANSACTIONS] CHECK CONSTRAINT [CK_STOCK_TRANSACTIONS_TYPE]
GO
/****** Object:  StoredProcedure [dbo].[sp_CancelOrder]    Script Date: 12/17/2026 9:00:22 PM ******/
SET ANSI_NULLS ON
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_CancelOrder]
    @OrderID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @CurrentStatus VARCHAR(20);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Get order status and lock the order
        SELECT @CurrentStatus = Status
        FROM ORDERS WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        -- 2. Check order existence
        IF @CurrentStatus IS NULL
        BEGIN
            THROW 50001, 'Order does not exist.', 1;
        END;

        -- 3. Check whether the order can be cancelled
        IF @CurrentStatus NOT IN ('PENDING', 'CONFIRMED')
        BEGIN
            THROW 50002, 'This order cannot be cancelled.', 1;
        END;

        -- 4. Check order details
        IF NOT EXISTS (
            SELECT 1
            FROM ORDER_DETAILS
            WHERE OrderID = @OrderID
        )
        BEGIN
            THROW 50003, 'Order has no details.', 1;
        END;

        -- 5. Restore product stock
        UPDATE P
        SET P.StockQuantity = P.StockQuantity + OD.Quantity
        FROM PRODUCTS P
        INNER JOIN ORDER_DETAILS OD
            ON P.ProductID = OD.ProductID
        WHERE OD.OrderID = @OrderID;

        -- 6. Update order status
        UPDATE ORDERS
        SET Status = 'CANCELLED'
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;

        SELECT
            @OrderID AS OrderID,
            'CANCELLED' AS Status,
            'Order cancelled successfully. Stock restored.' AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;

GO
/****** Object:  StoredProcedure [dbo].[sp_CreateOrder]    Script Date: 12/17/2026 9:00:22 PM ******/
SET ANSI_NULLS ON
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_CreateOrder]
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @StockQuantity INT;
    DECLARE @UnitPrice DECIMAL(10,2);
    DECLARE @OrderID INT;
    DECLARE @TotalAmount DECIMAL(12,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Validate quantity
        IF @Quantity <= 0
        BEGIN
            THROW 50001, 'Quantity must be greater than 0.', 1;
        END;

        -- 2. Check customer
        IF NOT EXISTS (
            SELECT 1
            FROM CUSTOMERS
            WHERE CustomerID = @CustomerID
        )
        BEGIN
            THROW 50002, 'Customer does not exist.', 1;
        END;

        -- 3. Get product information and lock its row
        SELECT
            @StockQuantity = StockQuantity,
            @UnitPrice = Price
        FROM PRODUCTS WITH (UPDLOCK, HOLDLOCK)
        WHERE ProductID = @ProductID;

        IF @UnitPrice IS NULL
        BEGIN
            THROW 50003, 'Product does not exist.', 1;
        END;

        -- 4. Check available stock
        IF @StockQuantity < @Quantity
        BEGIN
            THROW 50004, 'Insufficient stock.', 1;
        END;

        -- 5. Create order
        INSERT INTO ORDERS (CustomerID, TotalAmount, Status)
        VALUES (@CustomerID, 0, 'PENDING');

        SET @OrderID = SCOPE_IDENTITY();

        -- 6. Insert order details
        INSERT INTO ORDER_DETAILS
            (OrderID, ProductID, Quantity, UnitPrice)
        VALUES
            (@OrderID, @ProductID, @Quantity, @UnitPrice);

        -- 7. Deduct product stock
        UPDATE PRODUCTS
        SET StockQuantity = StockQuantity - @Quantity
        WHERE ProductID = @ProductID;

        -- 8. Calculate order total
        SELECT
            @TotalAmount = SUM(Quantity * UnitPrice)
        FROM ORDER_DETAILS
        WHERE OrderID = @OrderID;

        -- 9. Update order total
        UPDATE ORDERS
        SET TotalAmount = @TotalAmount
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;

        -- Return result
        SELECT
            @OrderID AS OrderID,
            @TotalAmount AS TotalAmount,
            'Order created successfully' AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;

GO
/****** Object:  StoredProcedure [dbo].[sp_CreateOrder_Multiple]    Script Date: 12/17/2026 9:00:22 PM ******/
SET ANSI_NULLS ON
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_CreateOrder_Multiple]
    @CustomerID INT,
    @Items dbo.OrderItemType READONLY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OrderID INT;
    DECLARE @TotalAmount DECIMAL(12,2);
    DECLARE @ItemCount INT;

    -- Temporary table variable to store validated products
    DECLARE @ValidatedItems TABLE
    (
        ProductID INT PRIMARY KEY,
        Quantity INT NOT NULL,
        UnitPrice DECIMAL(10,2) NOT NULL
    );

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Validate customer
        IF NOT EXISTS (
            SELECT 1
            FROM CUSTOMERS
            WHERE CustomerID = @CustomerID
        )
        BEGIN
            THROW 50001, 'Customer does not exist.', 1;
        END;

        -- 2. Validate item list
        SELECT @ItemCount = COUNT(*)
        FROM @Items;

        IF @ItemCount = 0
        BEGIN
            THROW 50002, 'Order must contain at least one product.', 1;
        END;

        -- 3. Get product prices and lock product rows
        INSERT INTO @ValidatedItems
            (ProductID, Quantity, UnitPrice)
        SELECT
            P.ProductID,
            I.Quantity,
            P.Price
        FROM PRODUCTS P WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN @Items I
            ON P.ProductID = I.ProductID;

        -- 4. Check whether all products exist
        IF (SELECT COUNT(*) FROM @ValidatedItems) <> @ItemCount
        BEGIN
            THROW 50003, 'One or more products do not exist.', 1;
        END;

        -- 5. Check stock availability
        IF EXISTS (
            SELECT 1
            FROM PRODUCTS P
            INNER JOIN @ValidatedItems I
                ON P.ProductID = I.ProductID
            WHERE P.StockQuantity < I.Quantity
        )
        BEGIN
            THROW 50004, 'Insufficient stock for one or more products.', 1;
        END;

        -- 6. Create order
        INSERT INTO ORDERS
            (CustomerID, TotalAmount, Status)
        VALUES
            (@CustomerID, 0, 'PENDING');

        SET @OrderID = SCOPE_IDENTITY();

        -- 7. Insert order details
        INSERT INTO ORDER_DETAILS
            (OrderID, ProductID, Quantity, UnitPrice)
        SELECT
            @OrderID,
            ProductID,
            Quantity,
            UnitPrice
        FROM @ValidatedItems;

        -- 8. Deduct stock
        UPDATE P
        SET P.StockQuantity = P.StockQuantity - I.Quantity
        FROM PRODUCTS P
        INNER JOIN @ValidatedItems I
            ON P.ProductID = I.ProductID;

        -- 9. Calculate total amount
        SELECT
            @TotalAmount = SUM(Quantity * UnitPrice)
        FROM @ValidatedItems;

        -- 10. Update order total
        UPDATE ORDERS
        SET TotalAmount = @TotalAmount
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;

        -- Return result
        SELECT
            @OrderID AS OrderID,
            @CustomerID AS CustomerID,
            @TotalAmount AS TotalAmount,
            'Order created successfully' AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;

GO
/****** Object:  StoredProcedure [dbo].[sp_GetOrderDetails]    Script Date: 12/17/2026 9:00:22 PM ******/
SET ANSI_NULLS ON
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetOrderDetails]
    @OrderID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        O.OrderID,
        C.FullName,
        O.OrderDate,
        P.ProductName,
        OD.Quantity,
        OD.UnitPrice,
        OD.Quantity * OD.UnitPrice AS Subtotal,
        O.Status
    FROM ORDERS O
    INNER JOIN CUSTOMERS C
        ON O.CustomerID = C.CustomerID
    INNER JOIN ORDER_DETAILS OD
        ON O.OrderID = OD.OrderID
    INNER JOIN PRODUCTS P
        ON OD.ProductID = P.ProductID
    WHERE
        (@OrderID IS NULL OR O.OrderID = @OrderID)
    ORDER BY O.OrderID;
END;

GO
/****** Object:  StoredProcedure [dbo].[sp_GetProducts]    Script Date: 12/17/2026 9:00:22 PM ******/
SET ANSI_NULLS ON
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetProducts]
    @CategoryID INT = NULL,
    @Keyword VARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.ProductID,
        P.ProductName,
        C.CategoryName,
        P.Price,
        P.StockQuantity
    FROM PRODUCTS P
    INNER JOIN CATEGORIES C
        ON P.CategoryID = C.CategoryID
    WHERE
        (@CategoryID IS NULL OR P.CategoryID = @CategoryID)
        AND
        (@Keyword IS NULL OR P.ProductName LIKE '%' + @Keyword + '%')
    ORDER BY P.ProductID;
END;

GO
/****** Object:  StoredProcedure [dbo].[sp_UpdateOrderStatus]    Script Date: 12/17/2026 9:00:22 PM ******/
SET ANSI_NULLS ON
GO
