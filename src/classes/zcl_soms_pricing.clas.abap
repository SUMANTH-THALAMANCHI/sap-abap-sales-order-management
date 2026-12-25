"! <p class="shorttext synchronized">SOMS pricing logic: volume discount and tax</p>
"! Pure calculation class. It has no database access, so it is fast
"! and easy to test with ABAP Unit.
"!
"! Business rules (assumptions, kept as constants so they are easy to change):
"!  - gross amount >= 100,000  -> 5 percent discount
"!  - gross amount >=  50,000  -> 2 percent discount
"!  - otherwise                -> no discount
"!  - tax (GST) of 18 percent is charged on the discounted amount
CLASS zcl_soms_pricing DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES ty_amount  TYPE p LENGTH 15 DECIMALS 2.
    TYPES ty_percent TYPE p LENGTH 4 DECIMALS 1.

    TYPES: BEGIN OF ty_result,
             gross_amount    TYPE ty_amount,
             discount_pct    TYPE ty_percent,
             discount_amount TYPE ty_amount,
             taxable_amount  TYPE ty_amount,
             tax_amount      TYPE ty_amount,
             net_payable     TYPE ty_amount,
           END OF ty_result.

    CONSTANTS:
      c_tier1_limit TYPE ty_amount  VALUE 50000,
      c_tier2_limit TYPE ty_amount  VALUE 100000,
      c_tier1_pct   TYPE ty_percent VALUE '2.0',
      c_tier2_pct   TYPE ty_percent VALUE '5.0',
      c_tax_pct     TYPE ty_percent VALUE '18.0'.

    "! Calculates discount, tax and the amount the customer has to pay.
    "! @parameter gross_amount | Order value before discount (must not be negative)
    "! @parameter result       | All calculated amounts
    "! @raising zcx_soms_error | Raised when the gross amount is negative
    METHODS calculate
      IMPORTING gross_amount  TYPE ty_amount
      RETURNING VALUE(result) TYPE ty_result
      RAISING   zcx_soms_error.
ENDCLASS.


CLASS zcl_soms_pricing IMPLEMENTATION.

  METHOD calculate.
    " P1: validate the input
    IF gross_amount < 0.
      RAISE EXCEPTION NEW zcx_soms_error( error_text = 'Gross amount cannot be negative' ).
    ENDIF.

    result-gross_amount = gross_amount.

    " P2: find the discount percentage (highest matching tier wins)
    IF gross_amount >= c_tier2_limit.
      result-discount_pct = c_tier2_pct.
    ELSEIF gross_amount >= c_tier1_limit.
      result-discount_pct = c_tier1_pct.
    ELSE.
      result-discount_pct = 0.
    ENDIF.

    " P3: calculate amounts. Each assignment rounds to 2 decimals.
    result-discount_amount = gross_amount * result-discount_pct / 100.
    result-taxable_amount  = gross_amount - result-discount_amount.
    result-tax_amount      = result-taxable_amount * c_tax_pct / 100.
    result-net_payable     = result-taxable_amount + result-tax_amount.
    " P4: the filled RESULT structure is returned to the caller
  ENDMETHOD.

ENDCLASS.
