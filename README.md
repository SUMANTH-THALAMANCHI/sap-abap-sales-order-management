# SAP ABAP Sales Order Management System

Custom **Sales Order Management System (SOMS)** built with SAP ABAP (ABAP Cloud style), developed during my **SAP ABAP Developer Internship (Noida)**.

## Overview

Sales teams need a simple way to create sales orders with proper validation and to view them in a report. SOMS provides database tables, business logic in ABAP classes, a CDS reporting view and a console demo with test cases.

> Note: This is a self-contained mini version built on its own tables (not the standard SAP SD module), so it can run on free SAP trial systems.

## Project Structure

| Path | Description |
|------|-------------|
| `SAP_ABAP_Project_Plan_Sales_Order_Management.docx` | Week 1: full project plan |
| `src/tables/` | Database tables: customer, material, order header, order item |
| `src/cds/` | CDS views: `ZSOMS_I_ORDER` (order list), `ZSOMS_I_ORDERITEM` (item details), `ZSOMS_I_CUSTSALES` (customer sales summary) |
| `src/classes/zcx_soms_error.clas.abap` | Exception class |
| `src/classes/zcl_soms_order_service.clas.abap` | Order creation and validations |
| `src/classes/zcl_soms_data_loader.clas.abap` | Sample data loader |
| `src/classes/zcl_soms_demo.clas.abap` | Console demo with 5 test scenarios |
| `src/classes/zcl_soms_report.clas.abap` | Report runner (order items, customer sales summary, low stock) |
| `src/classic/zsoms_order_report.prog.abap` | Classic ALV report with selection screen (classic ABAP systems only) |
| `src/tables/zsoms_billing.tabl.abap` | Week 3: billing document (invoice) table |
| `src/classes/zcl_soms_pricing.clas.abap` | Week 3: pricing logic (volume discount and tax), pure calculation |
| `src/classes/zcl_soms_pricing.clas.testclasses.abap` | Week 3: ABAP Unit tests (8 tests) |
| `src/classes/zcl_soms_billing_run.clas.abap` | Week 3: billing run (batch processing of due orders) |
| `src/classes/zcl_soms_billing_demo.clas.abap` | Week 3: demo runner for the billing run |
| `docs/verification/pricing_reference.py` | Independent Python check of the pricing rules (executed) |
| `tests/sandbox/` | Setup to run the ABAP classes and tests with the abaplint transpiler and SQLite (not SAP) |
| `docs/verification/sandbox_test_run_log.txt` | Log of the sandbox test run |
| `docs/screenshots/` | Images of the real terminal output (billing flow, unit tests, mutation check, Python check) and a screenshot of this repository. Not SAP screenshots. SAP screenshots will be added here after a run on an SAP system |
| `SAP_ABAP_Week3_Code_Development_Report.docx` | Week 3: code, flowcharts, pseudo-code, testing and challenges |
| `SAP_ABAP_Week4_Debugging_Testing_Report.docx` | Week 4: 9 bugs found, debugged, fixed and tested (real staged test log) |
| `week4/` | Week 4 material: buggy code, bug generator, 11-test suite, trace class, logs and output images |
| `docs/diagrams/` | ER diagram, data flow diagram, report layout |
| `SAP_ABAP_Week2_Data_Modelling_Report_Design.docx` | Week 2: data model and report design document |
| `docs/SETUP.md` | How to create and run the objects in ADT |
| `docs/TEST_CASES.md` | Test cases and results |

## Features

- Create sales order with multiple items (FR-01)
- Validations: customer exists, material exists, quantity > 0, delivery date not in past, stock available, credit limit (FR-04)
- Stock update after order creation
- Sales order report through CDS view (FR-05)
- Custom exception class for clean error handling (FR-08)
- Billing run: bills all due orders with volume discount (2 percent from 50,000, 5 percent from 100,000) and 18 percent tax, never bills an order twice, and continues when one order fails

## How to Run

See `docs/SETUP.md`. In short: create the objects in ADT, activate them, open `ZCL_SOMS_DEMO` and press F9.

## Project Status

| Stage | Status |
|-------|--------|
| Project plan and requirement analysis | Completed (Week 1) |
| Code (tables, logic, report, billing run, demo) | Written, execution on SAP pending |
| Pricing rules | Checked with an independent Python script (executed) |
| ABAP code executed in a sandbox (not SAP) | 10 of 10 tests passed: see `tests/sandbox/` and `docs/verification/sandbox_test_run_log.txt` |
| Activation and run on a real SAP system | Not done yet |
| Testing on a real SAP system | Pending (sandbox tests: 10 of 10 passed, see above) |
| Fiori/RAP UI, Smartform, authorization | Planned |

## Tools

SAP BTP ABAP Environment / ABAP Cloud Developer Trial, ABAP Development Tools (Eclipse), CDS, abapGit.

## Author

**Thalamanchi Sumanth** - SAP ABAP Developer Intern
