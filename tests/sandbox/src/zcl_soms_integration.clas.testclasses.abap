CLASS ltcl_integration DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS billing_end_to_end FOR TESTING RAISING cx_static_check.
    METHODS bad_order_does_not_stop_run FOR TESTING RAISING cx_static_check.
ENDCLASS.

CLASS ltcl_integration IMPLEMENTATION.
  METHOD billing_end_to_end.
    DATA(lo_orders) = NEW zcl_soms_order_service( ).
    DATA(lv_today)  = cl_abap_context_info=>get_system_date( ).
    DATA lv_due TYPE d.
    DATA lv_far TYPE d.
    DATA lv_run TYPE d.
    lv_due = lv_today + 7.
    lv_far = lv_today + 30.
    lv_run = lv_today + 10.

    NEW zcl_soms_data_loader( )->load_sample_data( ).

    DATA(lv_o1) = lo_orders->create_order( customer_id = '0000001001' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-LAPTOP' quantity = 2 ) ( material_id = 'MAT-MONITOR' quantity = 2 ) ) ).
    DATA(lv_o2) = lo_orders->create_order( customer_id = '0000001003' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-MONITOR' quantity = 6 ) ) ).
    DATA(lv_o3) = lo_orders->create_order( customer_id = '0000001003' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 8 ) ) ).
    DATA(lv_o4) = lo_orders->create_order( customer_id = '0000001001' delivery_date = lv_far
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 2 ) ) ).
    WRITE: / |Orders created: { lv_o1 }, { lv_o2 }, { lv_o3 }, { lv_o4 }|.

    DATA(lo_run) = NEW zcl_soms_billing_run( ).
    DATA(lt_log1) = lo_run->run( lv_run ).
    WRITE: / '--- Billing run 1 ---'.
    LOOP AT lt_log1 INTO DATA(ls_log).
      WRITE: / |order { ls_log-order_id }  invoice { ls_log-invoice_id }  success={ ls_log-success }  { ls_log-message }|.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lines( lt_log1 ) exp = 3 msg = 'Run 1 must bill 3 orders' ).

    DATA(lt_log2) = lo_run->run( lv_run ).
    WRITE: / '--- Billing run 2 (same date) ---'.
    LOOP AT lt_log2 INTO ls_log.
      WRITE: / |{ ls_log-message }|.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lines( lt_log2 ) exp = 1 msg = 'Run 2 must only report nothing to bill' ).

    SELECT invoice_id, order_id, customer_id, gross_amount, discount_amount, tax_amount, net_payable
      FROM zsoms_billing ORDER BY invoice_id INTO TABLE @DATA(lt_inv).
    WRITE: / '--- Invoices ---'.
    LOOP AT lt_inv INTO DATA(ls_inv).
      WRITE: / |invoice { ls_inv-invoice_id } order { ls_inv-order_id } customer { ls_inv-customer_id } gross { ls_inv-gross_amount } discount { ls_inv-discount_amount } tax { ls_inv-tax_amount } net { ls_inv-net_payable }|.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lines( lt_inv ) exp = 3 msg = 'Three invoices expected' ).
    cl_abap_unit_assert=>assert_equals( act = lt_inv[ 1 ]-net_payable exp = CONV zsoms_billing-net_payable( '143488.00' ) msg = 'Invoice 1 net' ).
    cl_abap_unit_assert=>assert_equals( act = lt_inv[ 2 ]-net_payable exp = CONV zsoms_billing-net_payable( '62445.60' )  msg = 'Invoice 2 net' ).
    cl_abap_unit_assert=>assert_equals( act = lt_inv[ 3 ]-net_payable exp = CONV zsoms_billing-net_payable( '11328.00' )  msg = 'Invoice 3 net' ).

    SELECT order_id, status FROM zsoms_so_hdr ORDER BY order_id INTO TABLE @DATA(lt_st).
    WRITE: / '--- Order status ---'.
    LOOP AT lt_st INTO DATA(ls_st).
      WRITE: / |order { ls_st-order_id } status { ls_st-status }|.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lt_st[ 1 ]-status exp = 'B' msg = 'Order 1 billed' ).
    cl_abap_unit_assert=>assert_equals( act = lt_st[ 4 ]-status exp = 'N' msg = 'Order 4 not due, stays N' ).

    SELECT material_id, stock FROM zsoms_material ORDER BY material_id INTO TABLE @DATA(lt_stock).
    WRITE: / '--- Stock after orders ---'.
    LOOP AT lt_stock INTO DATA(ls_stock).
      WRITE: / |{ ls_stock-material_id } stock { ls_stock-stock }|.
    ENDLOOP.
  ENDMETHOD.

  METHOD bad_order_does_not_stop_run.
    DATA(lo_orders) = NEW zcl_soms_order_service( ).
    DATA(lv_today)  = cl_abap_context_info=>get_system_date( ).
    DATA lv_due TYPE d.
    DATA lv_run TYPE d.
    lv_due = lv_today + 7.
    lv_run = lv_today + 10.

    NEW zcl_soms_data_loader( )->load_sample_data( ).
    DATA(lv_bad)  = lo_orders->create_order( customer_id = '0000001001' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 1 ) ) ).
    DATA(lv_good) = lo_orders->create_order( customer_id = '0000001001' delivery_date = lv_due
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 2 ) ) ).

    " Damage the first order on purpose: negative total makes the pricing raise an error
    UPDATE zsoms_so_hdr SET total_amount = -5 WHERE order_id = @lv_bad.

    DATA(lt_log) = NEW zcl_soms_billing_run( )->run( lv_run ).
    WRITE: / '--- Error isolation test ---'.
    LOOP AT lt_log INTO DATA(ls_log).
      WRITE: / |order { ls_log-order_id }  invoice { ls_log-invoice_id }  success={ ls_log-success }  { ls_log-message }|.
    ENDLOOP.

    cl_abap_unit_assert=>assert_equals( act = lines( lt_log ) exp = 2 msg = 'Both orders must appear in the log' ).
    cl_abap_unit_assert=>assert_equals( act = lt_log[ 1 ]-success exp = abap_false msg = 'Bad order must fail' ).
    cl_abap_unit_assert=>assert_equals( act = lt_log[ 2 ]-success exp = abap_true  msg = 'Good order must still be billed' ).

    SELECT SINGLE status FROM zsoms_so_hdr WHERE order_id = @lv_bad INTO @DATA(lv_status_bad).
    cl_abap_unit_assert=>assert_equals( act = lv_status_bad exp = 'N' msg = 'Failed order stays open (N)' ).
  ENDMETHOD.
ENDCLASS.
