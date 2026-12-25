"! Loads sample customers and materials so the app can be tested.
CLASS zcl_soms_data_loader DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS load_sample_data.
ENDCLASS.


CLASS zcl_soms_data_loader IMPLEMENTATION.
  METHOD load_sample_data.
    DELETE FROM zsoms_billing.
    DELETE FROM zsoms_so_item.
    DELETE FROM zsoms_so_hdr.
    DELETE FROM zsoms_customer.
    DELETE FROM zsoms_material.

    DATA lt_cust TYPE STANDARD TABLE OF zsoms_customer WITH EMPTY KEY.
    lt_cust = VALUE #(
      ( customer_id = '0000001001' customer_name = 'Sri Sai Traders'    city = 'Hyderabad' country = 'IN'
        credit_limit = 500000 currency_code = 'INR' )
      ( customer_id = '0000001002' customer_name = 'Lakshmi Enterprises' city = 'Karimnagar' country = 'IN'
        credit_limit = 100000 currency_code = 'INR' )
      ( customer_id = '0000001003' customer_name = 'Noida Tech Supplies' city = 'Noida' country = 'IN'
        credit_limit = 250000 currency_code = 'INR' ) ).
    INSERT zsoms_customer FROM TABLE @lt_cust.

    DATA lt_mat TYPE STANDARD TABLE OF zsoms_material WITH EMPTY KEY.
    lt_mat = VALUE #(
      ( material_id = 'MAT-LAPTOP'   description = 'Business Laptop'  unit = 'ST'
        price = 55000 currency_code = 'INR' stock = 20 )
      ( material_id = 'MAT-MONITOR'  description = '24 inch Monitor'  unit = 'ST'
        price = 9000  currency_code = 'INR' stock = 50 )
      ( material_id = 'MAT-KEYBOARD' description = 'Wireless Keyboard' unit = 'ST'
        price = 1200  currency_code = 'INR' stock = 100 ) ).
    INSERT zsoms_material FROM TABLE @lt_mat.
  ENDMETHOD.
ENDCLASS.
