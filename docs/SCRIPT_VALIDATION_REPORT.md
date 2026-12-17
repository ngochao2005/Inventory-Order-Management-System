# SQL Script Validation Report

## Scope and source of truth

- Source: `sql/InventoryManagementDB_FullBackup.sql` (SSMS Generate Scripts export, UTF-16).
- Target engine: SQL Server 2025 Express (compatibility level 170).
- The original full export is retained unchanged.
- Modular scripts are static extractions/reorganization of the source export. They have **not** been executed against SQL Server in this review.

## Object inventory

| Object type | Objects | Destination |
|---|---:|---|
| Tables | 6 | `02_Create_Tables.sql` |
| Primary keys | 6 | `02_Create_Tables.sql` |
| Foreign keys | 5 | `02_Create_Tables.sql` |
| Unique constraints | 3 | `02_Create_Tables.sql` |
| Default constraints | 5 | `02_Create_Tables.sql` |
| Check constraints | 8 | `02_Create_Tables.sql` |
| Sample data INSERT statements | 29 | `03_Insert_Sample_Data.sql` |
| User-defined table types | 1 | `04_Create_Types.sql` |
| Functions | 2 | `05_Create_Functions.sql` |
| Stored procedures | 6 | `06_Create_Stored_Procedures.sql` |
| Triggers | 1 | `07_Create_Triggers.sql` |
| Explicit nonclustered indexes | 4 | `08_Create_Indexes.sql` |

The source export contains one table type, two functions, six tables, six stored procedures, one trigger, and four explicit nonclustered indexes. The table definitions include their primary keys. Additional constraints are included in `02_Create_Tables.sql`.

## Corrections made to the previously split files

- `05_Create_Functions.sql` now contains only the two function definitions from the original export. The misplaced table type and table definition were removed from this file.
- `06_Create_Stored_Procedures.sql` now contains only the six stored procedure definitions. Misplaced indexes and table constraints were removed.
- `07_Create_Triggers.sql` now contains the complete `CREATE TRIGGER` definition and its enable statement. The misplaced `sp_UpdateOrderStatus` definition was moved to the procedure file.
- `08_Create_Indexes.sql` contains the four explicit nonclustered index definitions.
- `09_Test_Cases.sql` contains read-only smoke-check queries. These are starter checks, not a formal automated test suite and have not been executed.

## Recommended execution order

Run each file separately in SSMS, in this order, against a development/test environment:

1. `01_Create_Database.sql`
2. `02_Create_Tables.sql`
3. `03_Insert_Sample_Data.sql`
4. `04_Create_Types.sql`
5. `05_Create_Functions.sql`
6. `06_Create_Stored_Procedures.sql`
7. `07_Create_Triggers.sql`
8. `08_Create_Indexes.sql`
9. `09_Test_Cases.sql` (read-only checks)

`sp_CreateOrder_Multiple` depends on `dbo.OrderItemType`, so the type must exist before stored procedures are created. The trigger is created after sample data so loading the sample data does not produce trigger-generated stock-history rows.

## Important limitations and cautions

- SQL Server does not support `CREATE OR ALTER TYPE`. The type script checks `TYPE_ID` and creates the type only when it does not already exist. It does not alter an existing type definition.
- The database creation script uses SQL Server's default data/log locations rather than the machine-specific MDF/LDF paths in the original export.
- `03_Insert_Sample_Data.sql` is intended for a fresh database. Its existence checks prevent inserting a row when its key already exists, but do not reconcile existing rows whose values differ.
- The source defines a unique constraint on `CUSTOMERS.Email` while allowing NULL. In SQL Server, a single-column UNIQUE constraint permits only one NULL. This source behavior has been preserved, not redesigned.
- Function, procedure, and trigger definitions retain the source `CREATE` form. Re-running those scripts against an existing database will fail if the objects already exist; use a fresh test database or manually drop/alter the objects first.
- The source defines `UQ_ORDER_PRODUCT` on `(OrderID, ProductID)`. The multiple-item order procedure therefore cannot insert the same product twice as separate lines for one order.
- The source trigger logs stock changes caused by updates to `PRODUCTS.StockQuantity`. It is created after sample data to avoid recording initial seed loading as stock movement.
- The full backup/export includes local machine-specific file paths. Do not run the full export as a portable setup script on another machine; use the modular database script instead.

## Validation status

| Check | Status |
|---|---|
| Original export preserved | PASS (file retained unchanged) |
| Object sections mapped to correct modular files | PASS (static comparison to source markers) |
| Misplaced objects corrected | PASS |
| Machine-specific paths excluded from modular scripts | PASS |
| SQL syntax compiled/executed in SQL Server | NOT TESTED |
| Stored procedure business logic runtime-tested | NOT TESTED |
| Sample data and trigger behavior runtime-tested | NOT TESTED |

**Overall:** The modular file organization has been corrected by static source comparison. This is not a claim that the scripts have been executed successfully. Test the scripts on a separate development database before using them in any important environment.
