# Setup Guide (ABAP Cloud / SAP BTP ABAP Environment)

## Prerequisites
- An ABAP system: SAP BTP ABAP environment trial, or ABAP Cloud Developer Trial (Docker).
- Eclipse with ABAP Development Tools (ADT), connected to the system through an ABAP Cloud project.

## Create the objects (in this order)
1. Create a package `ZSOMS` (ADT: right click project > New > ABAP Package).
2. Tables: right click package > New > Other ABAP Repository Object > Dictionary > Database Table.
   Create `ZSOMS_CUSTOMER`, `ZSOMS_MATERIAL`, `ZSOMS_SO_HDR`, `ZSOMS_SO_ITEM`, `ZSOMS_BILLING`.
   Replace the generated source with the matching file in `src/tables/`. Activate (Ctrl+F3).
3. CDS views: New > Data Definition. Create `ZSOMS_I_ORDER`, `ZSOMS_I_ORDERITEM`, `ZSOMS_I_CUSTSALES` and paste the files from `src/cds/`. Activate.
4. Classes (New > ABAP Class). Paste the source from `src/classes/` and activate in this order:
   1. `ZCX_SOMS_ERROR`
   2. `ZCL_SOMS_ORDER_SERVICE`
   2a. `ZCL_SOMS_PRICING` (then open its tab Test Classes and paste `zcl_soms_pricing.clas.testclasses.abap`; run with Ctrl+Shift+F10)
   2b. `ZCL_SOMS_BILLING_RUN` (after ZCL_SOMS_PRICING)
   3. `ZCL_SOMS_DATA_LOADER`
   4. `ZCL_SOMS_DEMO`
   4a. `ZCL_SOMS_BILLING_DEMO` (run with F9: creates orders, runs billing twice, shows invoices)
   5. `ZCL_SOMS_REPORT` (run with F9 after the demo has created an order)
5. Classic systems only: create program `ZSOMS_ORDER_REPORT` (SE38) from `src/classic/` (not possible in ABAP Cloud).
6. Run: open `ZCL_SOMS_DEMO` and press **F9**. Output appears in the Console tab.

## Troubleshooting
Copy the exact error message from the Problems / Console view and fix the object it points to.
Common issues: object names must start with Z, activate dependent objects first, currency/unit annotations must match field names.
