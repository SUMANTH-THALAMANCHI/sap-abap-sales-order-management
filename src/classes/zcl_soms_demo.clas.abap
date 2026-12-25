"! Demo runner. In ADT: open this class and press F9 (Run as ABAP Application - Console).
CLASS zcl_soms_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_soms_demo IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA(lo_service) = NEW zcl_soms_order_service( ).
    DATA lv_future TYPE d.
    " Date arithmetic result must be stored in a variable of type D before it is passed on.
    lv_future = cl_abap_context_info=>get_system_date( ) + 7.

    out->write( '=== Step 1: Load sample data ===' ).
    NEW zcl_soms_data_loader( )->load_sample_data( ).
    out->write( 'Sample customers and materials loaded.' ).

    out->write( '=== Test 1: Valid order (FR-01) ===' ).
    TRY.
        DATA(lv_order) = lo_service->create_order(
          customer_id   = '0000001001'
          delivery_date = lv_future
          items         = VALUE #( ( material_id = 'MAT-LAPTOP'  quantity = 2 )
                                   ( material_id = 'MAT-MONITOR' quantity = 2 ) ) ).
        out->write( |Order created: { lv_order }| ).
      CATCH zcx_soms_error INTO DATA(lx1).
        out->write( |FAILED: { lx1->error_text }| ).
    ENDTRY.

    out->write( '=== Test 2: Unknown customer (FR-04) ===' ).
    TRY.
        lo_service->create_order(
          customer_id   = '0000009999'
          delivery_date = lv_future
          items         = VALUE #( ( material_id = 'MAT-KEYBOARD' quantity = 1 ) ) ).
      CATCH zcx_soms_error INTO DATA(lx2).
        out->write( |Expected error: { lx2->error_text }| ).
    ENDTRY.

    out->write( '=== Test 3: Insufficient stock (FR-04) ===' ).
    TRY.
        lo_service->create_order(
          customer_id   = '0000001001'
          delivery_date = lv_future
          items         = VALUE #( ( material_id = 'MAT-LAPTOP' quantity = 500 ) ) ).
      CATCH zcx_soms_error INTO DATA(lx3).
        out->write( |Expected error: { lx3->error_text }| ).
    ENDTRY.

    out->write( '=== Test 4: Credit limit exceeded (FR-04) ===' ).
    TRY.
        lo_service->create_order(
          customer_id   = '0000001002'
          delivery_date = lv_future
          items         = VALUE #( ( material_id = 'MAT-LAPTOP' quantity = 5 ) ) ).
      CATCH zcx_soms_error INTO DATA(lx4).
        out->write( |Expected error: { lx4->error_text }| ).
    ENDTRY.

    out->write( '=== Test 5: Quantity zero (FR-04) ===' ).
    TRY.
        lo_service->create_order(
          customer_id   = '0000001001'
          delivery_date = lv_future
          items         = VALUE #( ( material_id = 'MAT-MONITOR' quantity = 0 ) ) ).
      CATCH zcx_soms_error INTO DATA(lx5).
        out->write( |Expected error: { lx5->error_text }| ).
    ENDTRY.

    COMMIT WORK.

    out->write( '=== Sales Order Report (FR-05) ===' ).
    SELECT * FROM zsoms_i_order ORDER BY OrderId INTO TABLE @DATA(lt_orders).
    out->write( lt_orders ).

    out->write( '=== Remaining Stock ===' ).
    SELECT material_id, description, stock FROM zsoms_material ORDER BY material_id INTO TABLE @DATA(lt_stock).
    out->write( lt_stock ).
  ENDMETHOD.

ENDCLASS.
