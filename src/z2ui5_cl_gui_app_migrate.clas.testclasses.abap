CLASS ltcl_migrate DEFINITION FINAL
  FOR TESTING RISK LEVEL DANGEROUS DURATION SHORT.

  PRIVATE SECTION.
    METHODS three_tables_without_old FOR TESTING RAISING cx_static_check.

ENDCLASS.


CLASS ltcl_migrate IMPLEMENTATION.

  METHOD three_tables_without_old.

    " no old table in this system: a row per table, nothing found, nothing
    " copied - the three of the old addons, the variants and the layouts of
    " abap-cloud-gui
    DATA lt_count TYPE z2ui5_cl_gui_app_migrate=>ty_t_count.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_count.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_count.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_count.
    DATA temp6 LIKE sy-tabix.
    lt_count = z2ui5_cl_gui_app_migrate=>copy( ).

    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( lt_count ) ).
    READ TABLE lt_count INDEX 4 ASSIGNING <temp5>.
    cl_abap_unit_assert=>assert_equals( exp = `Z2UI5_T_19`
                                        act = to_upper( <temp5>-source ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Z2UI5_T_UK3`
                                        act = to_upper( <temp5>-target ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = <temp5>-copied ).


    temp2 = sy-tabix.
    READ TABLE lt_count INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Z2UI5_T_UK1`
                                        act = to_upper( <temp1>-target ) ).


    temp4 = sy-tabix.
    READ TABLE lt_count INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Z2UI5_T_11`
                                        act = to_upper( <temp3>-source ) ).


    temp6 = sy-tabix.
    READ TABLE lt_count INDEX 3 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = <temp5>-copied ).

  ENDMETHOD.

ENDCLASS.
