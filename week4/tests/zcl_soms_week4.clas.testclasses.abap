"! Week 4 test suite: 11 tests (6 pricing, 5 billing). Each test is linked to a bug (B1 - B9) or is a control test.
CLASS ltcl_week4 DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    TYPES ty_p TYPE p LENGTH 15 DECIMALS 2.
    DATA gv_today TYPE d.
    DATA gv_due   TYPE d.
    DATA gv_run   TYPE d.

    METHODS setup.
    METHODS create_three_orders RAISING zcx_soms_error.

    METHODS p1_no_discount_9600       FOR TESTING RAISING cx_static_check.
    METHODS p2_tier1_boundary_50000   FOR TESTING RAISING cx_static_check.
    METHODS p3_tier2_boundary_100000  FOR TESTING RAISING cx_static_check.
    METHODS p4_tax_after_discount     FOR TESTING RAISING cx_static_check.
    METHODS p5_decimals_kept_54000    FOR TESTING RAISING cx_static_check.
    METHODS p6_negative_amount        FOR TESTING.
    METHODS i1_order_due_on_run_date  FOR TESTING RAISING cx_static_check.
    METHODS i2_second_run_no_repeat   FOR TESTING RAISING cx_static_check.
    METHODS i3_bad_order_isolated     FOR TESTING RAISING cx_static_check.
    METHODS i4_invoice_numbers_unique FOR TESTING RAISING cx_static_check.
    METHODS i5_full_flow_amounts      FOR TESTING RAISING cx_static_check.
ENDCLASS.


CLASS ltcl_week4 IMPLEMENTATION.

  METHOD setup.
    gv_today = cl_abap_context_info=>get_system_date( ).
    gv_due = gv_today + 7.
    gv_run = gv_today + 10.
    NEW zcl_soms_data_loader( )->load_sample_data( ).
  ENDMETHOD.

  METHOD create_three_orders.
    DATA(lo) = NEW zcl_soms_order_service( ).
    lo->create_order( customer_id = '0000001001' delivery_date = gv_due
      items = VALUE #( ( material_id = 'MAT-LAPTOP' quantity = 2 ) ( material_id = 'MAT-MONITOR' quantity = 2 ) ) ).
    lo->create_order( customer_id = '0000001003' delivery_date = gv_due
      items = VALUE #( ( material_id = 'MAT-MONITOR' quantity = 6 ) ) ).
    lo->create_order( customer_id = '0000001003' delivery_date = gv_due
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 8 ) ) ).
  ENDMETHOD.

  " ---------- pricing tests ----------
  METHOD p1_no_discount_9600.            " control test (passes with and without bugs)
    DATA(res) = NEW zcl_soms_pricing( )->calculate( 9600 ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-tax_amount )  exp = CONV ty_p( '1728.00' )  msg = 'Tax for 9,600' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-net_payable ) exp = CONV ty_p( '11328.00' ) msg = 'Net for 9,600' ).
  ENDMETHOD.

  METHOD p2_tier1_boundary_50000.        " detects B2 at the tier boundary (wrong tax base)
    DATA(res) = NEW zcl_soms_pricing( )->calculate( 50000 ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-discount_amount ) exp = CONV ty_p( '1000.00' )  msg = 'Discount at 50,000' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-net_payable )     exp = CONV ty_p( '57820.00' ) msg = 'Net at 50,000' ).
  ENDMETHOD.

  METHOD p3_tier2_boundary_100000.       " detects B1
    DATA(res) = NEW zcl_soms_pricing( )->calculate( 100000 ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-discount_amount ) exp = CONV ty_p( '5000.00' )   msg = 'Discount at exactly 100,000 must be 5 percent' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-net_payable )     exp = CONV ty_p( '112100.00' ) msg = 'Net at 100,000' ).
  ENDMETHOD.

  METHOD p4_tax_after_discount.          " detects B2
    DATA(res) = NEW zcl_soms_pricing( )->calculate( 128000 ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-tax_amount )  exp = CONV ty_p( '21888.00' )  msg = 'Tax must be 18 percent of the discounted amount' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-net_payable ) exp = CONV ty_p( '143488.00' ) msg = 'Net for 128,000' ).
  ENDMETHOD.

  METHOD p5_decimals_kept_54000.         " detects B3
    DATA(res) = NEW zcl_soms_pricing( )->calculate( 54000 ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-tax_amount )  exp = CONV ty_p( '9525.60' )  msg = 'Tax must keep 2 decimals' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( res-net_payable ) exp = CONV ty_p( '62445.60' ) msg = 'Net for 54,000' ).
  ENDMETHOD.

  METHOD p6_negative_amount.             " control test
    TRY.
        NEW zcl_soms_pricing( )->calculate( -1 ).
        cl_abap_unit_assert=>fail( 'Exception expected for negative amount' ).
      CATCH zcx_soms_error.
    ENDTRY.
  ENDMETHOD.

  " ---------- billing run tests ----------
  METHOD i1_order_due_on_run_date.       " detects B4
    DATA(lo) = NEW zcl_soms_order_service( ).
    lo->create_order( customer_id = '0000001001' delivery_date = gv_run
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 2 ) ) ).
    DATA(lt_log) = NEW zcl_soms_billing_run( )->run( gv_run ).
    cl_abap_unit_assert=>assert_equals( act = lt_log[ 1 ]-invoice_id exp = CONV zsoms_billing-invoice_id( '9000000001' )
      msg = 'An order due exactly on the run date must be billed' ).
  ENDMETHOD.

  METHOD i2_second_run_no_repeat.        " detects B5 and B6
    create_three_orders( ).
    DATA(lo_run) = NEW zcl_soms_billing_run( ).
    lo_run->run( gv_run ).
    DATA(lt_log2) = lo_run->run( gv_run ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_log2 ) exp = 1 msg = 'Second run must only report nothing to bill' ).
    SELECT invoice_id FROM zsoms_billing INTO TABLE @DATA(lt_inv).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_inv ) exp = 3 msg = 'Still exactly 3 invoices after the second run' ).
  ENDMETHOD.

  METHOD i3_bad_order_isolated.          " detects B7
    DATA(lo) = NEW zcl_soms_order_service( ).
    DATA(lv_bad) = lo->create_order( customer_id = '0000001001' delivery_date = gv_due
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 1 ) ) ).
    lo->create_order( customer_id = '0000001001' delivery_date = gv_due
      items = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 2 ) ) ).
    UPDATE zsoms_so_hdr SET total_amount = -5 WHERE order_id = @lv_bad.
    DATA(lt_log) = NEW zcl_soms_billing_run( )->run( gv_run ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_log ) exp = 2 msg = 'Both orders must appear in the log' ).
    cl_abap_unit_assert=>assert_equals( act = lt_log[ 2 ]-success exp = abap_true msg = 'Good order must still be billed' ).
  ENDMETHOD.

  METHOD i4_invoice_numbers_unique.      " detects B8
    create_three_orders( ).
    DATA(lt_log) = NEW zcl_soms_billing_run( )->run( gv_run ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_log ) exp = 3 msg = 'Three log lines' ).
    cl_abap_unit_assert=>assert_equals( act = lt_log[ 2 ]-invoice_id exp = CONV zsoms_billing-invoice_id( '9000000002' ) msg = 'Second invoice number' ).
    cl_abap_unit_assert=>assert_equals( act = lt_log[ 3 ]-invoice_id exp = CONV zsoms_billing-invoice_id( '9000000003' ) msg = 'Third invoice number' ).
  ENDMETHOD.

  METHOD i5_full_flow_amounts.           " overall check of all amounts
    create_three_orders( ).
    NEW zcl_soms_billing_run( )->run( gv_run ).
    SELECT invoice_id, net_payable FROM zsoms_billing ORDER BY invoice_id INTO TABLE @DATA(lt_inv).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_inv ) exp = 3 msg = 'Three invoices' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( lt_inv[ 1 ]-net_payable ) exp = CONV ty_p( '143488.00' ) msg = 'Invoice 1 net' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( lt_inv[ 2 ]-net_payable ) exp = CONV ty_p( '62445.60' )  msg = 'Invoice 2 net' ).
    cl_abap_unit_assert=>assert_equals( act = CONV ty_p( lt_inv[ 3 ]-net_payable ) exp = CONV ty_p( '11328.00' )  msg = 'Invoice 3 net' ).
  ENDMETHOD.

ENDCLASS.
