# Sandbox execution of the ABAP code (no SAP system needed)

This folder lets anyone run the ABAP classes of this project on a normal computer.
It uses the open-source **abaplint transpiler** (ABAP to JavaScript), the **open-abap-core** library
and an in-memory **SQLite** database. **This is NOT an SAP system.** It checks syntax and logic, but
SAP-specific behaviour (ABAP Cloud release contracts, buffering, locks, authorizations) can only be
confirmed on a real SAP system.

## What is executed
- `ZCL_SOMS_PRICING` with its 8 ABAP Unit tests (`src/classes/zcl_soms_pricing.clas.testclasses.abap`)
- `ZCL_SOMS_ORDER_SERVICE`, `ZCL_SOMS_DATA_LOADER`, `ZCL_SOMS_BILLING_RUN` with a database
  (tables `ZSOMS_*` are created from the DDL sources by `gen_tabl.py`)
- 2 integration tests (`src/zcl_soms_integration.clas.testclasses.abap`): full billing flow and error isolation

## How to run
1. Install Node.js 20 or newer.
2. Create a working folder and run: `npm init -y` then
   `npm i @abaplint/cli @abaplint/transpiler-cli @abaplint/runtime @abaplint/database-sqlite`
3. Copy into the working folder: `abap_transpile.json`, `setup.mjs`, `gen_tabl.py`.
4. Create a folder `src` and copy into it: all files from `src/classes/` of the repository,
   the two files from `tests/sandbox/src/`, then run `python3 gen_tabl.py` (needs the table sources
   at `../proj/src/tables`; adjust the path in the script if your folder layout differs).
5. `npx abap_transpile abap_transpile.json`
6. `node output/index.mjs --keep-going`

The result of the last run is in `docs/verification/sandbox_test_run_log.txt`.
