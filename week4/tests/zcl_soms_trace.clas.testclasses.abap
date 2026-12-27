"! Trace (debug output) class: prints the intermediate values like the Variables view of a debugger would show them.
CLASS ltcl_trace DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS trace_pricing FOR TESTING RAISING cx_static_check.
    METHODS trace_billing FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_trace IMPLEMENTATION.
  METHOD trace_pricing.
    DATA(lo) = NEW zcl_soms_pricing( ).
    DATA lt_amounts TYPE STANDARD TABLE OF zcl_soms_pricing=>ty_amount WITH EMPTY KEY.
    APPEND 54000 TO lt_amounts.
    APPEND 100000 TO lt_amounts.
    APPEND 128000 TO lt_amounts.
    WRITE: / '--- TRACE pricing: intermediate values ---'.
    LOOP AT lt_amounts INTO DATA(lv_gross).
      DATA(res) = lo->calculate( lv_gross ).
      WRITE: / |gross { res-gross_amount } pct { res-discount_pct } discount { res-discount_amount } taxable { res-taxable_amount } tax { res-tax_amount } net { res-net_payable }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD trace_billing.
    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).
    DATA lv_due TYPE d.
    DATA lv_run TYPE d.
    lv_due = lv_today + 7.
    lv_run = lv_today + 10.
    NEW zcl_soms_data_loader( )->load_sample_data( ).
    DATA(lo) = NEW zcl_soms_order_service( ).
    lo->create_order( customer_id = '0000001001' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-LAPTOP' quantity = 2 ) ( material_id = 'MAT-MONITOR' quantity = 2 ) ) ).
    lo->create_order( customer_id = '0000001003' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-MONITOR' quantity = 6 ) ) ).
    lo->create_order( customer_id = '0000001003' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 8 ) ) ).
    DATA(lo_run) = NEW zcl_soms_billing_run( ).
    WRITE: / '--- TRACE billing run 1: log ---'.
    LOOP AT lo_run->run( lv_run ) INTO DATA(ls_log).
      WRITE: / |order { ls_log-order_id } invoice { ls_log-invoice_id } success={ ls_log-success } { ls_log-message }|.
    ENDLOOP.
    WRITE: / '--- TRACE billing run 2 (same date): log ---'.
    LOOP AT lo_run->run( lv_run ) INTO ls_log.
      WRITE: / |order { ls_log-order_id } invoice { ls_log-invoice_id } success={ ls_log-success } { ls_log-message }|.
    ENDLOOP.
    SELECT invoice_id, order_id, net_payable FROM zsoms_billing ORDER BY invoice_id, order_id INTO TABLE @DATA(lt_inv).
    WRITE: / '--- TRACE invoice table ---'.
    LOOP AT lt_inv INTO DATA(ls_inv).
      WRITE: / |invoice { ls_inv-invoice_id } order { ls_inv-order_id } net { ls_inv-net_payable }|.
    ENDLOOP.
    SELECT order_id, status FROM zsoms_so_hdr ORDER BY order_id INTO TABLE @DATA(lt_st).
    WRITE: / '--- TRACE order status ---'.
    LOOP AT lt_st INTO DATA(ls_st).
      WRITE: / |order { ls_st-order_id } status { ls_st-status }|.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
