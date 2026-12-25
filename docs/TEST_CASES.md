# Test Cases

| ID | Requirement | Scenario | Expected Result |
|----|-------------|----------|-----------------|
| TC-01 | FR-01 | Create order for customer 1001 with 2 laptops and 2 monitors | Order created, number starts at 5000000001 |
| TC-02 | FR-04 | Order for unknown customer 9999 | Error: customer does not exist |
| TC-03 | FR-04 | Order 500 laptops (stock is 20) | Error: insufficient stock |
| TC-04 | FR-04 | Customer 1002 (limit 100000) orders 5 laptops (275000) | Error: exceeds credit limit |
| TC-05 | FR-04 | Order with quantity 0 | Error: quantity must be greater than zero |
| TC-06 | FR-05 | Run report view `ZSOMS_I_ORDER` after TC-01 | One order row with customer name and total 128000 |
| TC-07 | FR-01 | Check stock after TC-01 | Laptops 18, monitors 48 |

## Week 3: Pricing and Billing Run

| ID | Level | Scenario | Expected Result |
|----|-------|----------|-----------------|
| TC-08 | Unit | Gross 9,600 | Discount 0, tax 1,728.00, net 11,328.00 |
| TC-09 | Unit | Gross 50,000 (boundary tier 1) | 2 percent, discount 1,000.00, net 57,820.00 |
| TC-10 | Unit | Gross 49,999.99 | 0 percent discount |
| TC-11 | Unit | Gross 54,000 | Discount 1,080.00, tax 9,525.60, net 62,445.60 |
| TC-12 | Unit | Gross 100,000 (boundary tier 2) | 5 percent, discount 5,000.00, net 112,100.00 |
| TC-13 | Unit | Gross 128,000 | Discount 6,400.00, tax 21,888.00, net 143,488.00 |
| TC-14 | Unit | Gross 0 and gross -1 | Net 0.00 and exception for negative amount |
| TC-15 | Integration | Billing demo: 3 due orders, 1 not due | 3 invoices (143,488.00 / 62,445.60 / 11,328.00), order 4 stays N |
| TC-16 | Integration | Second billing run on same date | No orders due, no duplicate invoices |
| TC-17 | Integration | One order has a negative total (damaged on purpose), another is fine | Bad order logged as error and stays N, good order is billed |

The expected values of TC-08 to TC-14 were verified with `docs/verification/pricing_reference.py` (executed). ABAP execution is pending.

## Test Results
Fill in after running `ZCL_SOMS_DEMO` (add screenshots in `docs/screenshots/`).

| ID | Result | Date |
|----|--------|------|
| TC-01 | Pending | |
| TC-02 | Pending | |
| TC-03 | Pending | |
| TC-04 | Pending | |
| TC-05 | Pending | |
| TC-06 | Pending | |
| TC-07 | Pending | |
| TC-08 to TC-14 (ABAP Unit) | PASS in sandbox (not SAP); expected values also verified in Python | 2026-12-25 |
| TC-15 | PASS in sandbox (not SAP), see docs/verification/sandbox_test_run_log.txt | 2026-12-25 |
| TC-16 | PASS in sandbox (not SAP) | 2026-12-25 |
| TC-17 | PASS in sandbox (not SAP) | 2026-12-25 |
