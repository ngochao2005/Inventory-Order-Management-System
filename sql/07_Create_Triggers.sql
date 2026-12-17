USE [InventoryManagementDB];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   TRIGGER [dbo].[trg_Products_StockHistory]
ON [dbo].[PRODUCTS]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO STOCK_TRANSACTIONS
    (
        ProductID,
        ChangeQuantity,
        StockBefore,
        StockAfter,
        TransactionType
    )
    SELECT
        i.ProductID,
        i.StockQuantity - d.StockQuantity,
        d.StockQuantity,
        i.StockQuantity,
        CASE
            WHEN i.StockQuantity > d.StockQuantity
                THEN 'STOCK_IN'
            ELSE 'STOCK_OUT'
        END
    FROM inserted i
    INNER JOIN deleted d
        ON i.ProductID = d.ProductID
    WHERE i.StockQuantity <> d.StockQuantity;
END;

GO
ALTER TABLE [dbo].[PRODUCTS] ENABLE TRIGGER [trg_Products_StockHistory]
GO
