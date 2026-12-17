USE [InventoryManagementDB];
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_UpdateOrderStatus]
    @OrderID INT,
    @NewStatus VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @CurrentStatus VARCHAR(20);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Validate new status
        IF @NewStatus NOT IN ('CONFIRMED', 'COMPLETED')
        BEGIN
            THROW 50001, 'Invalid target status.', 1;
        END;

        -- 2. Get current status and lock the order
        SELECT @CurrentStatus = Status
        FROM ORDERS WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        -- 3. Check order existence
        IF @CurrentStatus IS NULL
        BEGIN
            THROW 50002, 'Order does not exist.', 1;
        END;

        -- 4. Validate status transition
        IF NOT (
            (@CurrentStatus = 'PENDING' AND @NewStatus = 'CONFIRMED')
            OR
            (@CurrentStatus = 'CONFIRMED' AND @NewStatus = 'COMPLETED')
        )
        BEGIN
            THROW 50003, 'Invalid order status transition.', 1;
        END;

        -- 5. Update status
        UPDATE ORDERS
        SET Status = @NewStatus
        WHERE OrderID = @OrderID;

        COMMIT TRANSACTION;

        SELECT
            @OrderID AS OrderID,
            @CurrentStatus AS PreviousStatus,
            @NewStatus AS CurrentStatus,
            'Order status updated successfully.' AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;

GO
/****** Object:  Trigger [dbo].[trg_Products_StockHistory]    Script Date: 12/17/2026 9:00:23 PM ******/
SET ANSI_NULLS ON
GO

ALTER TABLE [dbo].[PRODUCTS] ENABLE TRIGGER [trg_Products_StockHistory];
GO
