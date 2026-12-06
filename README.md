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
| `src/cds/zsoms_i_order.ddls.asddls` | CDS view entity for the sales order report |
| `src/classes/zcx_soms_error.clas.abap` | Exception class |
| `src/classes/zcl_soms_order_service.clas.abap` | Order creation and validations |
| `src/classes/zcl_soms_data_loader.clas.abap` | Sample data loader |
| `src/classes/zcl_soms_demo.clas.abap` | Console demo with 5 test scenarios |
| `docs/SETUP.md` | How to create and run the objects in ADT |
| `docs/TEST_CASES.md` | Test cases and results |

## Features

- Create sales order with multiple items (FR-01)
- Validations: customer exists, material exists, quantity > 0, delivery date not in past, stock available, credit limit (FR-04)
- Stock update after order creation
- Sales order report through CDS view (FR-05)
- Custom exception class for clean error handling (FR-08)

## How to Run

See `docs/SETUP.md`. In short: create the objects in ADT, activate them, open `ZCL_SOMS_DEMO` and press F9.

## Project Status

| Stage | Status |
|-------|--------|
| Project plan and requirement analysis | Completed (Week 1) |
| Code (tables, logic, report, demo) | Written, testing pending |
| Testing | Pending |
| Fiori/RAP UI, Smartform, authorization | Planned |

## Tools

SAP BTP ABAP Environment / ABAP Cloud Developer Trial, ABAP Development Tools (Eclipse), CDS, abapGit.

## Author

**Thalamanchi Sumanth** - SAP ABAP Developer Intern
