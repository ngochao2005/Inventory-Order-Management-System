USE [InventoryManagementDB];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[fn_GetCustomerRevenue]
(
    @CustomerID INT
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @TotalRevenue DECIMAL(18,2);

    SELECT
        @TotalRevenue = ISNULL(
            SUM(OD.Quantity * OD.UnitPrice), 0
        )
    FROM ORDERS O
    INNER JOIN ORDER_DETAILS OD
        ON O.OrderID = OD.OrderID
    WHERE O.CustomerID = @CustomerID
      AND O.Status IN ('CONFIRMED', 'COMPLETED');

    RETURN @TotalRevenue;
END;

GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   FUNCTION [dbo].[fn_GetLowStockProducts]
(
    @Threshold INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        ProductID,
        ProductName,
        StockQuantity
    FROM PRODUCTS
    WHERE StockQuantity <= @Threshold
);

GO
