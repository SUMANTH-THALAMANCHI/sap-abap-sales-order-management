"! <p class="shorttext synchronized">SOMS billing run</p>
"! Business problem: finance needs to bill all sales orders that are due
"! (status N and delivery date reached) with volume discount and 18 percent tax,
"! without billing any order twice and without stopping when one order fails.
"!
"! Modules: RUN (main loop) -> BILL_ORDER (one order) -> ZCL_SOMS_PRICING (calculation)
"! Commit is done by the caller (for example the demo class), so that the
"! caller decides about the transaction.
CLASS zcl_soms_billing_run DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_log_entry,
             order_id   TYPE zsoms_so_hdr-order_id,
             invoice_id TYPE zsoms_billing-invoice_id,
             success    TYPE abap_boolean,
             message    TYPE string,
           END OF ty_log_entry,
           tt_log TYPE STANDARD TABLE OF ty_log_entry WITH EMPTY KEY.

    "! Bills all open orders whose delivery date is on or before the run date.
    "! @parameter run_date | Orders with delivery date up to this date are billed
    "! @parameter log      | One entry per processed order (success or error)
    METHODS run
      IMPORTING run_date   TYPE d
      RETURNING VALUE(log) TYPE tt_log.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_order,
             order_id      TYPE zsoms_so_hdr-order_id,
             customer_id   TYPE zsoms_so_hdr-customer_id,
             total_amount  TYPE zsoms_so_hdr-total_amount,
             currency_code TYPE zsoms_so_hdr-currency_code,
           END OF ty_order.

    CONSTANTS:
      c_status_new    TYPE zsoms_so_hdr-status VALUE 'N',
      c_status_billed TYPE zsoms_so_hdr-status VALUE 'B'.

    "! Next free invoice number. It is read from the database once per run
    "! and then counted up in memory (saves one database read per order).
    DATA mv_next_invoice TYPE zsoms_billing-invoice_id.

    METHODS read_start_invoice_id
      RETURNING VALUE(start_id) TYPE zsoms_billing-invoice_id.

    METHODS bill_order
      IMPORTING order             TYPE ty_order
                run_date          TYPE d
      RETURNING VALUE(invoice_id) TYPE zsoms_billing-invoice_id
      RAISING   zcx_soms_error.
ENDCLASS.


CLASS zcl_soms_billing_run IMPLEMENTATION.

  METHOD run.
    " R1: read all orders that are due, in one database call.
    "     Only the 4 needed columns are read (no SELECT *).
    SELECT order_id, customer_id, total_amount, currency_code
      FROM zsoms_so_hdr
      WHERE status        = @c_status_new
        AND delivery_date <= @run_date
      ORDER BY order_id
      INTO TABLE @DATA(lt_orders).

    " R2: nothing to bill -> log one message and stop
    IF lt_orders IS INITIAL.
      APPEND VALUE #( success = abap_true
                      message = |No orders due for billing on { run_date DATE = ISO }| ) TO log.
      RETURN.
    ENDIF.

    " R3: read the start invoice number once (not once per order)
    mv_next_invoice = read_start_invoice_id( ).

    " R4: take the orders one by one.
    " R5: bill each order. An error in one order is caught here,
    " R6: logged, and the loop continues with the next order.
    LOOP AT lt_orders INTO DATA(ls_order).
      TRY.
          DATA(lv_invoice) = bill_order( order    = CORRESPONDING #( ls_order )
                                         run_date = run_date ).
          APPEND VALUE #( order_id   = ls_order-order_id
                          invoice_id = lv_invoice
                          success    = abap_true
                          message    = 'Billed successfully' ) TO log.
        CATCH zcx_soms_error INTO DATA(lx_error).
          APPEND VALUE #( order_id = ls_order-order_id
                          success  = abap_false
                          message  = lx_error->error_text ) TO log.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.


  METHOD bill_order.
    " B1: calculate amounts first. If this fails, nothing is changed in the database.
    DATA(ls_price) = NEW zcl_soms_pricing( )->calculate( CONV #( order-total_amount ) ).

    " B2: "claim" the order. The UPDATE only succeeds while the status is still N,
    "     so the same order can never be billed twice (even by a parallel run).
    UPDATE zsoms_so_hdr
      SET status = @c_status_billed
      WHERE order_id = @order-order_id
        AND status   = @c_status_new.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_soms_error(
        error_text = |Order { order-order_id } is no longer open for billing| ).
    ENDIF.

    " B3: build the invoice row, B4: write it
    DATA(ls_invoice) = VALUE zsoms_billing(
      invoice_id      = mv_next_invoice
      order_id        = order-order_id
      customer_id     = order-customer_id
      billing_date    = run_date
      gross_amount    = ls_price-gross_amount
      discount_amount = ls_price-discount_amount
      tax_amount      = ls_price-tax_amount
      net_payable     = ls_price-net_payable
      currency_code   = order-currency_code ).

    INSERT zsoms_billing FROM @ls_invoice.
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_soms_error(
        error_text = |Invoice for order { order-order_id } could not be saved| ).
    ENDIF.

    " B5: return the invoice number and count the next number up in memory
    invoice_id      = mv_next_invoice.
    mv_next_invoice = mv_next_invoice + 1.
  ENDMETHOD.


  METHOD read_start_invoice_id.
    DATA lv_max TYPE zsoms_billing-invoice_id.
    SELECT MAX( invoice_id ) FROM zsoms_billing INTO @lv_max.
    IF lv_max IS INITIAL.
      start_id = '9000000001'.
    ELSE.
      start_id = lv_max + 1.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
