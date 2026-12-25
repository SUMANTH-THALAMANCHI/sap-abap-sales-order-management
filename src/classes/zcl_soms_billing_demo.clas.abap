"! Demo runner for the billing run. In ADT: open this class and press F9.
"! It creates 4 orders (3 due, 1 not due yet), runs billing twice and shows the invoices.
CLASS zcl_soms_billing_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_soms_billing_demo IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA(lo_orders) = NEW zcl_soms_order_service( ).
    DATA(lv_today)  = cl_abap_context_info=>get_system_date( ).
    " Dates are calculated into variables of type D first (an arithmetic expression
    " cannot be passed directly to a parameter of type D).
    DATA lv_due      TYPE d.
    DATA lv_far      TYPE d.
    DATA lv_run_date TYPE d.
    lv_due      = lv_today + 7.
    lv_far      = lv_today + 30.
    lv_run_date = lv_today + 10.

    out->write( '=== Step 1: Load sample data ===' ).
    NEW zcl_soms_data_loader( )->load_sample_data( ).

    out->write( '=== Step 2: Create 4 orders ===' ).
    TRY.
        " Order 1: 128,000 -> tier 2 (5 percent), delivery in 7 days
        DATA(lv_o1) = lo_orders->create_order(
          customer_id   = '0000001001'
          delivery_date = lv_due
          items         = VALUE #( ( material_id = 'MAT-LAPTOP'  quantity = 2 )
                                   ( material_id = 'MAT-MONITOR' quantity = 2 ) ) ).
        " Order 2: 54,000 -> tier 1 (2 percent), delivery in 7 days
        DATA(lv_o2) = lo_orders->create_order(
          customer_id   = '0000001003'
          delivery_date = lv_due
          items         = VALUE #( ( material_id = 'MAT-MONITOR' quantity = 6 ) ) ).
        " Order 3: 9,600 -> no discount, delivery in 7 days
        DATA(lv_o3) = lo_orders->create_order(
          customer_id   = '0000001003'
          delivery_date = lv_due
          items         = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 8 ) ) ).
        " Order 4: 2,400, delivery in 30 days -> NOT due at the run date below
        DATA(lv_o4) = lo_orders->create_order(
          customer_id   = '0000001001'
          delivery_date = lv_far
          items         = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 2 ) ) ).
        out->write( |Created orders: { lv_o1 }, { lv_o2 }, { lv_o3 }, { lv_o4 }| ).
      CATCH zcx_soms_error INTO DATA(lx).
        out->write( |Order creation failed: { lx->error_text }| ).
        RETURN.
    ENDTRY.

    out->write( '=== Step 3: Billing run (run date = today + 10 days) ===' ).
    DATA(lo_run) = NEW zcl_soms_billing_run( ).
    out->write( lo_run->run( lv_run_date ) ).

    out->write( '=== Step 4: Second run, nothing may be billed twice ===' ).
    out->write( lo_run->run( lv_run_date ) ).

    COMMIT WORK.

    out->write( '=== Step 5: Invoices created ===' ).
    SELECT invoice_id, order_id, customer_id, gross_amount, discount_amount,
           tax_amount, net_payable, currency_code
      FROM zsoms_billing
      ORDER BY invoice_id
      INTO TABLE @DATA(lt_invoices).
    out->write( lt_invoices ).

    out->write( '=== Step 6: Order status after billing (B = billed, N = open) ===' ).
    SELECT order_id, status, delivery_date
      FROM zsoms_so_hdr
      ORDER BY order_id
      INTO TABLE @DATA(lt_status).
    out->write( lt_status ).
  ENDMETHOD.

ENDCLASS.
