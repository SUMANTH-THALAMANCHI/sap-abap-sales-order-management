CLASS zcx_soms_error DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    DATA error_text TYPE string READ-ONLY.

    METHODS constructor
      IMPORTING error_text TYPE string OPTIONAL
                previous   LIKE previous OPTIONAL.
ENDCLASS.


CLASS zcx_soms_error IMPLEMENTATION.
  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    me->error_text = error_text.
  ENDMETHOD.
ENDCLASS.
