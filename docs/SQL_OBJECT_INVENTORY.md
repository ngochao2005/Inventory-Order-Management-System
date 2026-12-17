# SQL Object Inventory

Source of truth: `sql/InventoryManagementDB_FullBackup.sql` (original SSMS export; retained unchanged).

## Database objects

| Object | Type | Destination |
|---|---|---|
| InventoryManagementDB | Database | `sql/01_Create_Database.sql` |
| CATEGORIES | Table | `sql/02_Create_Tables.sql` |
| CUSTOMERS | Table | `sql/02_Create_Tables.sql` |
| PRODUCTS | Table | `sql/02_Create_Tables.sql` |
| ORDERS | Table | `sql/02_Create_Tables.sql` |
| ORDER_DETAILS | Table | `sql/02_Create_Tables.sql` |
| STOCK_TRANSACTIONS | Table | `sql/02_Create_Tables.sql` |
| dbo.OrderItemType | User-defined table type | `sql/04_Create_Types.sql` |
| dbo.fn_GetCustomerRevenue | Scalar function | `sql/05_Create_Functions.sql` |
| dbo.fn_GetLowStockProducts | Inline table-valued function | `sql/05_Create_Functions.sql` |
| dbo.sp_CancelOrder | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| dbo.sp_CreateOrder | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| dbo.sp_CreateOrder_Multiple | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| dbo.sp_GetOrderDetails | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| dbo.sp_GetProducts | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| dbo.sp_UpdateOrderStatus | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| dbo.trg_Products_StockHistory | DML trigger | `sql/07_Create_Triggers.sql` |
| IX_ORDER_DETAILS_ProductID | Nonclustered index | `sql/08_Create_Indexes.sql` |
| IX_ORDERS_CustomerID | Nonclustered index | `sql/08_Create_Indexes.sql` |
| IX_ORDERS_OrderDate | Nonclustered index | `sql/08_Create_Indexes.sql` |
| IX_PRODUCTS_CategoryID | Nonclustered index | `sql/08_Create_Indexes.sql` |

## Constraints

The six primary keys, five foreign keys, three unique constraints, five default constraints, and eight check constraints are defined in `sql/02_Create_Tables.sql`.

## Sample data

`sql/03_Insert_Sample_Data.sql` contains the source export's 29 INSERT statements, reorganized to load parent rows before dependent rows:

- CATEGORIES: 3 rows
- CUSTOMERS: 3 rows
- PRODUCTS: 6 rows
- ORDERS: 5 rows
- ORDER_DETAILS: 10 rows
- STOCK_TRANSACTIONS: 2 rows

## Dependency and execution order

1. `01_Create_Database.sql`
2. `02_Create_Tables.sql`
3. `03_Insert_Sample_Data.sql`
4. `04_Create_Types.sql`
5. `05_Create_Functions.sql`
6. `06_Create_Stored_Procedures.sql`
7. `07_Create_Triggers.sql`
8. `08_Create_Indexes.sql`
9. `09_Test_Cases.sql` (read-only smoke checks)

The table-valued parameter in `sp_CreateOrder_Multiple` requires `dbo.OrderItemType`, so create the type before procedures. The trigger is created after sample data so seed loading does not create trigger-generated stock-history records.
