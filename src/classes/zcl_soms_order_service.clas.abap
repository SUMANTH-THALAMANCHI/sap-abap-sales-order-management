"! Sales order business logic: validations (FR-04) and order creation (FR-01).
CLASS zcl_soms_order_service DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_item_input,
             material_id TYPE zsoms_so_item-material_id,
             quantity    TYPE zsoms_so_item-quantity,
           END OF ty_item_input,
           tt_item_input TYPE STANDARD TABLE OF ty_item_input WITH EMPTY KEY.

    "! Creates a sales order after validating customer, date, material, quantity, stock and credit limit.
    METHODS create_order
      IMPORTING customer_id   TYPE zsoms_so_hdr-customer_id
                delivery_date TYPE zsoms_so_hdr-delivery_date
                items         TYPE tt_item_input
      RETURNING VALUE(order_id) TYPE zsoms_so_hdr-order_id
      RAISING   zcx_soms_error.

  PRIVATE SECTION.
    CONSTANTS c_status_new TYPE zsoms_so_hdr-status VALUE 'N'.

    METHODS get_next_order_id
      RETURNING VALUE(next_id) TYPE zsoms_so_hdr-order_id.
ENDCLASS.


CLASS zcl_soms_order_service IMPLEMENTATION.

  METHOD create_order.
    DATA lt_items TYPE STANDARD TABLE OF zsoms_so_item WITH EMPTY KEY.
    DATA ls_hdr   TYPE zsoms_so_hdr.
    DATA lv_total TYPE zsoms_so_hdr-total_amount.
    DATA lv_net   TYPE zsoms_so_item-net_amount.

    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

    " --- Header level validations ---
    IF items IS INITIAL.
      RAISE EXCEPTION NEW zcx_soms_error( error_text = 'Order must contain at least one item' ).
    ENDIF.

    IF delivery_date < lv_today.
      RAISE EXCEPTION NEW zcx_soms_error( error_text = 'Delivery date cannot be in the past' ).
    ENDIF.

    SELECT SINGLE credit_limit, currency_code
      FROM zsoms_customer
      WHERE customer_id = @customer_id
      INTO @DATA(ls_customer).
    IF sy-subrc <> 0.
      RAISE EXCEPTION NEW zcx_soms_error( error_text = |Customer { customer_id } does not exist| ).
    ENDIF.

    DATA(lv_order_id) = get_next_order_id( ).

    " --- Item level validations ---
    LOOP AT items INTO DATA(ls_input).

      IF ls_input-quantity <= 0.
        RAISE EXCEPTION NEW zcx_soms_error(
          error_text = |Quantity must be greater than zero for material { ls_input-material_id }| ).
      ENDIF.

      SELECT SINGLE unit, price, stock
        FROM zsoms_material
        WHERE material_id = @ls_input-material_id
        INTO @DATA(ls_mat).
      IF sy-subrc <> 0.
        RAISE EXCEPTION NEW zcx_soms_error(
          error_text = |Material { ls_input-material_id } does not exist| ).
      ENDIF.

      IF ls_mat-stock < ls_input-quantity.
        RAISE EXCEPTION NEW zcx_soms_error(
          error_text = |Insufficient stock for material { ls_input-material_id }| ).
      ENDIF.

      lv_net = ls_mat-price * ls_input-quantity.
      lv_total = lv_total + lv_net.

      APPEND VALUE #( order_id      = lv_order_id
                      item_no       = ( lines( lt_items ) + 1 ) * 10
                      material_id   = ls_input-material_id
                      quantity      = ls_input-quantity
                      unit          = ls_mat-unit
                      net_amount    = lv_net
                      currency_code = ls_customer-currency_code ) TO lt_items.
    ENDLOOP.

    " --- Credit limit check ---
    IF lv_total > ls_customer-credit_limit.
      RAISE EXCEPTION NEW zcx_soms_error(
        error_text = |Order total { lv_total } exceeds credit limit { ls_customer-credit_limit }| ).
    ENDIF.

    " --- Save ---
    ls_hdr = VALUE #( order_id      = lv_order_id
                      customer_id   = customer_id
                      order_date    = lv_today
                      delivery_date = delivery_date
                      status        = c_status_new
                      total_amount  = lv_total
                      currency_code = ls_customer-currency_code
                      created_by    = cl_abap_context_info=>get_user_technical_name( ) ).

    INSERT zsoms_so_hdr FROM @ls_hdr.
    INSERT zsoms_so_item FROM TABLE @lt_items.

    LOOP AT lt_items INTO DATA(ls_saved).
      UPDATE zsoms_material
        SET stock = stock - @ls_saved-quantity
        WHERE material_id = @ls_saved-material_id.
    ENDLOOP.

    order_id = lv_order_id.
  ENDMETHOD.


  METHOD get_next_order_id.
    DATA lv_max TYPE zsoms_so_hdr-order_id.
    SELECT MAX( order_id ) FROM zsoms_so_hdr INTO @lv_max.
    IF lv_max IS INITIAL.
      next_id = '5000000001'.
    ELSE.
      next_id = lv_max + 1.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
