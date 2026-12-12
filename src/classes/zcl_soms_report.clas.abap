"! Report runner for SOMS. In ADT: open this class and press F9.
"! Shows: order list, order items, customer sales summary and low stock materials.
CLASS zcl_soms_report DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_soms_report IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    out->write( '=== Report 1: Order items (header + item + material) ===' ).
    SELECT OrderId, ItemNo, MaterialId, MaterialDescription, Quantity, Unit, NetAmount, Currency
      FROM zsoms_i_orderitem
      ORDER BY OrderId, ItemNo
      INTO TABLE @DATA(lt_items).
    out->write( lt_items ).

    out->write( '=== Report 2: Customer-wise sales summary ===' ).
    SELECT CustomerId, CustomerName, OrderCount, TotalSales, Currency
      FROM zsoms_i_custsales
      ORDER BY TotalSales DESCENDING
      INTO TABLE @DATA(lt_sales).
    out->write( lt_sales ).

    out->write( '=== Report 3: Low stock materials (stock below 30) ===' ).
    SELECT material_id, description, stock, unit
      FROM zsoms_material
      WHERE stock < 30
      ORDER BY stock
      INTO TABLE @DATA(lt_low).
    out->write( lt_low ).

  ENDMETHOD.

ENDCLASS.
