"! Local test class (ABAP Unit) for ZCL_SOMS_PRICING.
"! In ADT: open ZCL_SOMS_PRICING > tab "Test Classes", paste this code, then Ctrl+Shift+F10
"! (Run As > ABAP Unit Test).
CLASS ltcl_pricing DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zcl_soms_pricing.

    METHODS setup.
    METHODS no_discount_below_tier1   FOR TESTING RAISING cx_static_check.
    METHODS tier1_exact_boundary      FOR TESTING RAISING cx_static_check.
    METHODS tier1_normal_case         FOR TESTING RAISING cx_static_check.
    METHODS just_below_tier1          FOR TESTING RAISING cx_static_check.
    METHODS tier2_exact_boundary      FOR TESTING RAISING cx_static_check.
    METHODS tier2_normal_case         FOR TESTING RAISING cx_static_check.
    METHODS zero_amount               FOR TESTING RAISING cx_static_check.
    METHODS negative_amount_raises    FOR TESTING.
ENDCLASS.


CLASS ltcl_pricing IMPLEMENTATION.

  METHOD setup.
    cut = NEW #( ).
  ENDMETHOD.

  METHOD no_discount_below_tier1.
    DATA(res) = cut->calculate( 9600 ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_pct    exp = CONV zcl_soms_pricing=>ty_percent( '0.0' )     msg = 'Discount % for 9,600' ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_amount exp = CONV zcl_soms_pricing=>ty_amount( '0.00' )     msg = 'Discount amount for 9,600' ).
    cl_abap_unit_assert=>assert_equals( act = res-tax_amount      exp = CONV zcl_soms_pricing=>ty_amount( '1728.00' )  msg = 'Tax for 9,600' ).
    cl_abap_unit_assert=>assert_equals( act = res-net_payable     exp = CONV zcl_soms_pricing=>ty_amount( '11328.00' ) msg = 'Net payable for 9,600' ).
  ENDMETHOD.

  METHOD tier1_exact_boundary.
    DATA(res) = cut->calculate( 50000 ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_pct    exp = CONV zcl_soms_pricing=>ty_percent( '2.0' )     msg = 'Boundary 50,000 must get tier 1' ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_amount exp = CONV zcl_soms_pricing=>ty_amount( '1000.00' )  msg = 'Discount for 50,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-net_payable     exp = CONV zcl_soms_pricing=>ty_amount( '57820.00' ) msg = 'Net payable for 50,000' ).
  ENDMETHOD.

  METHOD tier1_normal_case.
    DATA(res) = cut->calculate( 54000 ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_amount exp = CONV zcl_soms_pricing=>ty_amount( '1080.00' )  msg = 'Discount for 54,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-taxable_amount  exp = CONV zcl_soms_pricing=>ty_amount( '52920.00' ) msg = 'Taxable for 54,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-tax_amount      exp = CONV zcl_soms_pricing=>ty_amount( '9525.60' )  msg = 'Tax for 54,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-net_payable     exp = CONV zcl_soms_pricing=>ty_amount( '62445.60' ) msg = 'Net payable for 54,000' ).
  ENDMETHOD.

  METHOD just_below_tier1.
    DATA(res) = cut->calculate( CONV zcl_soms_pricing=>ty_amount( '49999.99' ) ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_pct exp = CONV zcl_soms_pricing=>ty_percent( '0.0' ) msg = '49,999.99 must not get a discount' ).
  ENDMETHOD.

  METHOD tier2_exact_boundary.
    DATA(res) = cut->calculate( 100000 ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_pct    exp = CONV zcl_soms_pricing=>ty_percent( '5.0' )      msg = 'Boundary 100,000 must get tier 2' ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_amount exp = CONV zcl_soms_pricing=>ty_amount( '5000.00' )   msg = 'Discount for 100,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-net_payable     exp = CONV zcl_soms_pricing=>ty_amount( '112100.00' ) msg = 'Net payable for 100,000' ).
  ENDMETHOD.

  METHOD tier2_normal_case.
    DATA(res) = cut->calculate( 128000 ).
    cl_abap_unit_assert=>assert_equals( act = res-discount_amount exp = CONV zcl_soms_pricing=>ty_amount( '6400.00' )   msg = 'Discount for 128,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-taxable_amount  exp = CONV zcl_soms_pricing=>ty_amount( '121600.00' ) msg = 'Taxable for 128,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-tax_amount      exp = CONV zcl_soms_pricing=>ty_amount( '21888.00' )  msg = 'Tax for 128,000' ).
    cl_abap_unit_assert=>assert_equals( act = res-net_payable     exp = CONV zcl_soms_pricing=>ty_amount( '143488.00' ) msg = 'Net payable for 128,000' ).
  ENDMETHOD.

  METHOD zero_amount.
    DATA(res) = cut->calculate( 0 ).
    cl_abap_unit_assert=>assert_equals( act = res-net_payable exp = CONV zcl_soms_pricing=>ty_amount( '0.00' ) msg = 'Zero order has zero payable' ).
  ENDMETHOD.

  METHOD negative_amount_raises.
    TRY.
        cut->calculate( -1 ).
        cl_abap_unit_assert=>fail( 'Exception expected for negative amount' ).
      CATCH zcx_soms_error.
        " expected - test passes
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
