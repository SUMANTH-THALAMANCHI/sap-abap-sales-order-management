*&---------------------------------------------------------------------*
*& Report ZSOMS_ORDER_REPORT
*& Classic ALV report with selection screen.
*& NOTE: uses classic ABAP (selection screen + CL_SALV_TABLE). It works on
*&       classic systems (on-premise / S/4HANA / Docker ABAP Platform trial)
*&       but NOT in ABAP Cloud language version (BTP ABAP environment).
*&---------------------------------------------------------------------*
REPORT zsoms_order_report.

DATA: gv_cust TYPE zsoms_so_hdr-customer_id,
      gv_date TYPE zsoms_so_hdr-order_date,
      gv_stat TYPE zsoms_so_hdr-status.

SELECT-OPTIONS: s_cust FOR gv_cust,
                s_date FOR gv_date,
                s_stat FOR gv_stat.

START-OF-SELECTION.

  " Select only required columns, filter in the database, single JOIN (no SELECT in loop)
  SELECT h~order_id, h~customer_id, c~customer_name, h~order_date,
         h~status, h~total_amount, h~currency_code
    FROM zsoms_so_hdr AS h
    INNER JOIN zsoms_customer AS c ON c~customer_id = h~customer_id
    WHERE h~customer_id IN @s_cust
      AND h~order_date  IN @s_date
      AND h~status      IN @s_stat
    ORDER BY h~order_id
    INTO TABLE @DATA(gt_orders).

  IF gt_orders IS INITIAL.
    MESSAGE 'No sales orders found for the selection' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(go_alv)
                              CHANGING  t_table      = gt_orders ).
      go_alv->get_functions( )->set_all( abap_true ).
      go_alv->get_columns( )->set_optimize( abap_true ).
      go_alv->get_display_settings( )->set_striped_pattern( abap_true ).
      go_alv->display( ).
    CATCH cx_salv_msg INTO DATA(gx_salv).
      MESSAGE gx_salv->get_text( ) TYPE 'E'.
  ENDTRY.
