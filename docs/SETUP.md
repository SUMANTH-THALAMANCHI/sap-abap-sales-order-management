# Setup Guide (ABAP Cloud / SAP BTP ABAP Environment)

## Prerequisites
- An ABAP system: SAP BTP ABAP environment trial, or ABAP Cloud Developer Trial (Docker).
- Eclipse with ABAP Development Tools (ADT), connected to the system through an ABAP Cloud project.

## Create the objects (in this order)
1. Create a package `ZSOMS` (ADT: right click project > New > ABAP Package).
2. Tables: right click package > New > Other ABAP Repository Object > Dictionary > Database Table.
   Create `ZSOMS_CUSTOMER`, `ZSOMS_MATERIAL`, `ZSOMS_SO_HDR`, `ZSOMS_SO_ITEM`.
   Replace the generated source with the matching file in `src/tables/`. Activate (Ctrl+F3).
3. CDS view: New > Data Definition, name `ZSOMS_I_ORDER`. Paste `src/cds/zsoms_i_order.ddls.asddls`. Activate.
4. Classes (New > ABAP Class). Paste the source from `src/classes/` and activate in this order:
   1. `ZCX_SOMS_ERROR`
   2. `ZCL_SOMS_ORDER_SERVICE`
   3. `ZCL_SOMS_DATA_LOADER`
   4. `ZCL_SOMS_DEMO`
5. Run: open `ZCL_SOMS_DEMO` and press **F9**. Output appears in the Console tab.

## Troubleshooting
Copy the exact error message from the Problems / Console view and fix the object it points to.
Common issues: object names must start with Z, activate dependent objects first, currency/unit annotations must match field names.
