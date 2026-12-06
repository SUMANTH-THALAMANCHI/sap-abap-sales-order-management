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
