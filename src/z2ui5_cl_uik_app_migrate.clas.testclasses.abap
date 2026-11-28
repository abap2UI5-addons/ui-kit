CLASS ltcl_migrate DEFINITION FINAL
  FOR TESTING RISK LEVEL DANGEROUS DURATION SHORT.

  PRIVATE SECTION.
    METHODS three_tables_without_old FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_migrate IMPLEMENTATION.

  METHOD three_tables_without_old.

    " no old table in this system: three rows, nothing found, nothing copied
    DATA(lt_count) = z2ui5_cl_uik_app_migrate=>copy( ).

    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_count ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Z2UI5_T_UK1`
                                        act = to_upper( lt_count[ 1 ]-target ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Z2UI5_T_11`
                                        act = to_upper( lt_count[ 1 ]-source ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lt_count[ 3 ]-copied ).

  ENDMETHOD.

ENDCLASS.
