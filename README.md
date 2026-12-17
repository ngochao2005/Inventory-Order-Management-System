# Inventory & Order Management System

A SQL Server database project for managing product inventory, customers, orders, order details, and stock movement history.

## Technology

- Microsoft SQL Server 2025 Express
- T-SQL
- SQL Server Management Studio (SSMS)

## Repository structure

```text
sql/
  InventoryManagementDB_FullBackup.sql
  01_Create_Database.sql
  02_Create_Tables.sql
  03_Insert_Sample_Data.sql
  04_Create_Types.sql
  05_Create_Functions.sql
  06_Create_Stored_Procedures.sql
  07_Create_Triggers.sql
  08_Create_Indexes.sql
  09_Test_Cases.sql
docs/
  SQL_OBJECT_INVENTORY.md
  SCRIPT_VALIDATION_REPORT.md
screenshots/
```

## Setup

1. Open SSMS and connect to your SQL Server 2025 Express instance.
2. Open and execute each modular script in `sql/` separately, in numeric order from `01` to `08`.
3. Review `09_Test_Cases.sql` and execute its read-only checks in the development database.
4. Read `docs/SCRIPT_VALIDATION_REPORT.md` for known limitations and validation scope.

**Important:** Use a development/test instance first. The full export is retained as a reference/archive and contains machine-specific database file paths; use the modular scripts for setup.

## Main database objects

- 6 tables: categories, customers, products, orders, order details, stock transactions
- 6 stored procedures for product lookup, order lookup, order creation, cancellation, and status updates
- 2 functions for customer revenue and low-stock products
- 1 trigger to record product stock changes
- 1 table-valued parameter type for multi-product order creation
- 4 explicit nonclustered indexes

## Validation

The scripts have been statically compared against the original SSMS export and the object-placement errors in the earlier split have been corrected. They have **not** yet been executed against SQL Server as part of this packaging step. See the validation report before running them.
