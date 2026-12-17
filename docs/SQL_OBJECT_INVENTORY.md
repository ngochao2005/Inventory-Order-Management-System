# SQL Object Inventory

Source of truth: `sql/InventoryManagementDB_FullBackup.sql`

## Object inventory

| Object name | Object type | Destination script |
|---|---|---|
| InventoryManagementDB | Database | `sql/01_Create_Database.sql` |
| CATEGORIES | Table | `sql/02_Create_Tables.sql` |
| CUSTOMERS | Table | `sql/02_Create_Tables.sql` |
| PRODUCTS | Table | `sql/02_Create_Tables.sql` |
| ORDERS | Table | `sql/02_Create_Tables.sql` |
| ORDER_DETAILS | Table | `sql/02_Create_Tables.sql` |
| STOCK_TRANSACTIONS | Table | `sql/02_Create_Tables.sql` |
| PK_CATEGORIES | Primary key | `sql/02_Create_Tables.sql` |
| PK_CUSTOMERS | Primary key | `sql/02_Create_Tables.sql` |
| PK_PRODUCTS | Primary key | `sql/02_Create_Tables.sql` |
| PK_ORDERS | Primary key | `sql/02_Create_Tables.sql` |
| PK_ORDER_DETAILS | Primary key | `sql/02_Create_Tables.sql` |
| PK_STOCK_TRANSACTIONS | Primary key | `sql/02_Create_Tables.sql` |
| UQ_CATEGORIES_NAME | Unique constraint | `sql/02_Create_Tables.sql` |
| UQ_CUSTOMERS_EMAIL | Unique constraint | `sql/02_Create_Tables.sql` |
| UQ_ORDER_PRODUCT | Unique constraint | `sql/02_Create_Tables.sql` |
| DF_ORDERS_DATE | Default constraint | `sql/02_Create_Tables.sql` |
| DF_ORDERS_TOTAL | Default constraint | `sql/02_Create_Tables.sql` |
| DF_ORDERS_STATUS | Default constraint | `sql/02_Create_Tables.sql` |
| DF_PRODUCTS_STOCK | Default constraint | `sql/02_Create_Tables.sql` |
| DF_STOCK_TRANSACTIONS_DATE | Default constraint | `sql/02_Create_Tables.sql` |
| FK_ORDER_DETAILS_ORDERS | Foreign key | `sql/02_Create_Tables.sql` |
| FK_ORDER_DETAILS_PRODUCTS | Foreign key | `sql/02_Create_Tables.sql` |
| FK_ORDERS_CUSTOMERS | Foreign key | `sql/02_Create_Tables.sql` |
| FK_PRODUCTS_CATEGORIES | Foreign key | `sql/02_Create_Tables.sql` |
| FK_STOCK_TRANSACTIONS_PRODUCTS | Foreign key | `sql/02_Create_Tables.sql` |
| CK_ORDER_DETAILS_PRICE | Check constraint | `sql/02_Create_Tables.sql` |
| CK_ORDER_DETAILS_QUANTITY | Check constraint | `sql/02_Create_Tables.sql` |
| CK_ORDERS_STATUS | Check constraint | `sql/02_Create_Tables.sql` |
| CK_ORDERS_TOTAL | Check constraint | `sql/02_Create_Tables.sql` |
| CK_PRODUCTS_PRICE | Check constraint | `sql/02_Create_Tables.sql` |
| CK_PRODUCTS_STOCK | Check constraint | `sql/02_Create_Tables.sql` |
| CK_STOCK_TRANSACTIONS_CHANGE | Check constraint | `sql/02_Create_Tables.sql` |
| CK_STOCK_TRANSACTIONS_TYPE | Check constraint | `sql/02_Create_Tables.sql` |
| OrderItemType | User-defined table type | `sql/04_Create_Types.sql` |
| fn_GetCustomerRevenue | Scalar function | `sql/05_Create_Functions.sql` |
| fn_GetLowStockProducts | Table-valued function | `sql/05_Create_Functions.sql` |
| sp_CancelOrder | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| sp_CreateOrder | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| sp_CreateOrder_Multiple | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| sp_GetOrderDetails | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| sp_GetProducts | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| sp_UpdateOrderStatus | Stored procedure | `sql/06_Create_Stored_Procedures.sql` |
| trg_Products_StockHistory | Trigger | `sql/07_Create_Triggers.sql` |
| IX_ORDER_DETAILS_ProductID | Nonclustered index | `sql/08_Create_Indexes.sql` |
| IX_ORDERS_CustomerID | Nonclustered index | `sql/08_Create_Indexes.sql` |
| IX_ORDERS_OrderDate | Nonclustered index | `sql/08_Create_Indexes.sql` |
| IX_PRODUCTS_CategoryID | Nonclustered index | `sql/08_Create_Indexes.sql` |
| CATEGORIES sample rows | 3 identity rows | `sql/03_Insert_Sample_Data.sql` |
| CUSTOMERS sample rows | 3 identity rows | `sql/03_Insert_Sample_Data.sql` |
| PRODUCTS sample rows | 6 identity rows | `sql/03_Insert_Sample_Data.sql` |
| ORDERS sample rows | 5 identity rows | `sql/03_Insert_Sample_Data.sql` |
| ORDER_DETAILS sample rows | 10 identity rows | `sql/03_Insert_Sample_Data.sql` |
| STOCK_TRANSACTIONS sample rows | 2 identity rows | `sql/03_Insert_Sample_Data.sql` |

## Dependency order

1. `01_Create_Database.sql` creates and selects `InventoryManagementDB`.
2. `02_Create_Tables.sql` creates parent tables first: `CATEGORIES`, `CUSTOMERS`, `PRODUCTS`, `ORDERS`, `ORDER_DETAILS`, and `STOCK_TRANSACTIONS`.
3. `03_Insert_Sample_Data.sql` loads parent rows before child rows: categories, customers, products, orders, order details, then stock transactions.
4. `04_Create_Types.sql` creates `dbo.OrderItemType`, required by `sp_CreateOrder_Multiple`.
5. `05_Create_Functions.sql` creates both functions. The functions use existing tables.
6. `06_Create_Stored_Procedures.sql` creates procedures after tables, types, and functions.
7. `07_Create_Triggers.sql` creates and enables the product stock-history trigger.
8. `08_Create_Indexes.sql` creates the four explicitly exported nonclustered indexes.
9. `09_Test_Cases.sql` is a read-only template because the source export contains no test cases.

## Detected issues and uncertainties

- The source export contains a local database file path in `01_Create_Database.sql` and is removed from modular scripts, as required.
- `03_Insert_Sample_Data.sql` guards each row by primary key. Existing rows with the same key are not updated, so reruns cannot detect or correct differing values.
- The original `ORDER_DETAILS` sample data block is listed before the `ORDERS` block in the export, but constraints are after data. The modular script reverses only the execution order of data blocks as needed by foreign-key constraints.
- `ORDER_DETAILS` sample values contain `OrderDetailID` 1-6 and 8-11, with ID 7 absent. No missing row was invented.
- SQL Server does not support `CREATE OR ALTER TYPE`; `04_Create_Types.sql` therefore checks `TYPE_ID` and creates the type only when absent. An existing type is not altered.
- The source export includes no test statements or test framework calls.

