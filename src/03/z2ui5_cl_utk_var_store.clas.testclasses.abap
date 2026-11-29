" the server store of the selection variants against its table - DANGEROUS,
" it writes Z2UI5_UTK1; every row of the test app goes in teardown
CLASS ltcl_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL DANGEROUS.

  PRIVATE SECTION.
    CONSTANTS cv_app TYPE string VALUE `ZZ_GUI_TEST_VAR_STORE`.

    DATA mo_store TYPE REF TO z2ui5_cl_utk_var_store.

    METHODS setup.
    METHODS teardown.
    "! every row of the test app - SETUP and TEARDOWN cannot call each other
    METHODS delete_test_rows.

    METHODS variant
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_var_store=>ty_s_variant.

    "! a row of another user, written past the store
    METHODS row_of_other
      IMPORTING
        name      TYPE clike
        is_shared    TYPE abap_bool
        is_protected TYPE abap_bool.

    METHODS save_load_delete FOR TESTING RAISING z2ui5_cx_utk_util_error.
    METHODS other_users_variants FOR TESTING RAISING z2ui5_cx_utk_util_error.
    METHODS long_name_and_payload FOR TESTING RAISING z2ui5_cx_utk_util_error.

ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD setup.

    mo_store = z2ui5_cl_utk_var_store=>factory( ).
    delete_test_rows( ).

  ENDMETHOD.

  METHOD teardown.

    delete_test_rows( ).

  ENDMETHOD.

  METHOD delete_test_rows.

    DATA temp1 TYPE z2ui5_utk1-handle01.
    DATA lv_app LIKE temp1.
    temp1 = cv_app.

    lv_app = temp1.
    DELETE FROM z2ui5_utk1 WHERE handle01 = @lv_app
                             AND control  = @z2ui5_cl_utk_layo_db=>cv_control_variant.
    " the store commits its writes, so the cleanup commits too
    COMMIT WORK.

  ENDMETHOD.

  METHOD variant.
    DATA temp2 TYPE z2ui5_cl_utk_var_store=>ty_t_value.
    DATA temp3 LIKE LINE OF temp2.
    DATA temp4 TYPE string_table.

    result-name = name.
    result-text = `Lufthansa in the first quarter`.

    CLEAR temp2.

    temp3-name = `P_CARRID`.
    temp3-kind = z2ui5_cl_utk_var_store=>cs_kind-parameter.
    temp3-sign = `I`.
    temp3-option = `EQ`.
    temp3-low = `LH`.
    temp3-high = ``.
    INSERT temp3 INTO TABLE temp2.
    temp3-name = `S_DATE`.
    temp3-kind = z2ui5_cl_utk_var_store=>cs_kind-select_option.
    temp3-sign = `I`.
    temp3-option = `BT`.
    temp3-low = `20260101`.
    temp3-high = `20260331`.
    INSERT temp3 INTO TABLE temp2.
    result-values = temp2.

    CLEAR temp4.
    INSERT `P_CARRID` INTO TABLE temp4.
    result-protect = temp4.

  ENDMETHOD.

  METHOD row_of_other.

    DATA ls_db TYPE z2ui5_utk_s_var_head.
    DATA ls_head TYPE z2ui5_utk1.

    ls_db-uuid      = z2ui5_cl_utk_util_context=>uuid_get_c32( ).
    ls_db-handle01  = cv_app.
    ls_db-handle04  = z2ui5_cl_utk_var_store=>cv_kind.
    ls_db-name      = name.
    ls_db-owner     = `ZZ_OTHER`.
    ls_db-protected = is_protected.
    IF is_shared = abap_false.
      ls_db-uname = `ZZ_OTHER`.
    ENDIF.
    ls_db-data = z2ui5_cl_utk_var_store=>data_of_variant( variant( name ) ).
    ls_head = z2ui5_cl_utk_layo_db=>head_of_variant( ls_db ).
    MODIFY z2ui5_utk1 FROM ls_head.

  ENDMETHOD.

  METHOD save_load_delete.

    DATA ls_variant TYPE z2ui5_cl_utk_var_store=>ty_s_variant.
    DATA lt_variant TYPE z2ui5_cl_utk_var_store=>ty_t_variant.
    DATA ls_loaded LIKE LINE OF lt_variant.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_variant.
    DATA temp2 LIKE sy-tabix.
    DATA temp6 TYPE string.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_variant.
    DATA temp8 LIKE sy-tabix.
    ls_variant = variant( `Q1` ).
    ls_variant-shared = abap_true.
    mo_store->save( app     = cv_app
                    variant = ls_variant ).


    lt_variant = mo_store->load( cv_app ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_variant )
                                        exp = 1 ).



    temp2 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_loaded = <temp1>.
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-name
                                        exp = `Q1` ).
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-text
                                        exp = ls_variant-text ).
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-values
                                        exp = ls_variant-values ).
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-protect
                                        exp = ls_variant-protect ).

    temp6 = sy-uname.
    cl_abap_unit_assert=>assert_equals( act = ls_loaded-owner
                                        exp = temp6 ).
    cl_abap_unit_assert=>assert_true( ls_loaded-shared ).
    cl_abap_unit_assert=>assert_true( mo_store->check_sharing( ) ).

    " saved again, private: one row, no longer shared
    ls_variant-shared = abap_false.
    mo_store->save( app     = cv_app
                    variant = ls_variant ).
    lt_variant = mo_store->load( cv_app ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_variant )
                                        exp = 1 ).


    temp8 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_false( <temp7>-shared ).

    mo_store->delete( app  = cv_app
                      name = `Q1` ).
    cl_abap_unit_assert=>assert_initial( mo_store->load( cv_app ) ).

  ENDMETHOD.

  METHOD long_name_and_payload.

    " a name of 40 characters, the payload as the store writes it
    DATA ls_variant TYPE z2ui5_cl_utk_var_store=>ty_s_variant.
    DATA lt_variant TYPE z2ui5_cl_utk_var_store=>ty_t_variant.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_variant.
    DATA temp10 LIKE sy-tabix.
    DATA ls_back TYPE z2ui5_cl_utk_var_store=>ty_s_variant.
    ls_variant = variant( `A123456789B123456789C123456789D123456789` ).
    mo_store->save( app     = cv_app
                    variant = ls_variant ).

    lt_variant = mo_store->load( cv_app ).


    temp10 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = <temp9>-name
                                        exp = ls_variant-name ).

    ls_back = z2ui5_cl_utk_var_store=>variant_of_data( z2ui5_cl_utk_var_store=>data_of_variant( ls_variant ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_back-values
                                        exp = ls_variant-values ).
    cl_abap_unit_assert=>assert_initial( z2ui5_cl_utk_var_store=>variant_of_data( `no XML` ) ).

  ENDMETHOD.

  METHOD other_users_variants.
    DATA lt_variant TYPE z2ui5_cl_utk_var_store=>ty_t_variant.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_variant.
    DATA temp12 LIKE sy-tabix.
    DATA temp13 TYPE z2ui5_utk1-handle01.
    DATA lv_app LIKE temp13.
    DATA temp14 TYPE z2ui5_utk1-layout.
    DATA lv_private LIKE temp14.
    DATA lv_owner TYPE z2ui5_utk1-owner.
    DATA ls_open TYPE z2ui5_cl_utk_var_store=>ty_s_variant.
    DATA temp15 TYPE z2ui5_utk1-layout.
    DATA lv_open LIKE temp15.
DATA BEGIN OF ls_saved.
DATA owner TYPE z2ui5_utk1-owner.
DATA uname TYPE z2ui5_utk1-uname.
DATA END OF ls_saved.

    " a protected, shared variant of another user and a private one
    row_of_other( name         = `THEIRS`
                  is_shared    = abap_true
                  is_protected = abap_true ).
    row_of_other( name         = `PRIVATE`
                  is_shared    = abap_false
                  is_protected = abap_false ).


    lt_variant = mo_store->load( cv_app ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_variant )
                                        exp = 1 ).


    temp12 = sy-tabix.
    READ TABLE lt_variant INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( act = <temp11>-name
                                        exp = `THEIRS` ).

    TRY.
        mo_store->save( app     = cv_app
                        variant = variant( `THEIRS` ) ).
        cl_abap_unit_assert=>fail( `a protected variant of another user was changed` ).
      CATCH z2ui5_cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.
    TRY.
        mo_store->delete( app  = cv_app
                          name = `THEIRS` ).
        cl_abap_unit_assert=>fail( `a protected variant of another user was deleted` ).
      CATCH z2ui5_cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.

    " private - not saved over: it was lost, and the new one went to its owner
    TRY.
        mo_store->save( app     = cv_app
                        variant = variant( `PRIVATE` ) ).
        cl_abap_unit_assert=>fail( `a private variant of another user was saved over` ).
      CATCH z2ui5_cx_utk_util_error ##NO_HANDLER.
        " refused, as it should be
    ENDTRY.
    mo_store->delete( app  = cv_app
                      name = `PRIVATE` ).

    temp13 = cv_app.

    lv_app = temp13.

    temp14 = `PRIVATE`.

    lv_private = temp14.

    SELECT SINGLE owner FROM z2ui5_utk1 INTO @lv_owner
      WHERE handle01 = @lv_app AND layout = @lv_private
      .
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = lv_owner
                                        exp = `ZZ_OTHER` ).

    " shared, not protected: saved over by this user, it stays shared - the
    " sharing is the owner's, not the checkbox of who saved it
    row_of_other( name         = `OPEN`
                  is_shared    = abap_true
                  is_protected = abap_false ).

    ls_open = variant( `OPEN` ).
    ls_open-shared = abap_false.
    mo_store->save( app     = cv_app
                    variant = ls_open ).

    temp15 = `OPEN`.

    lv_open = temp15.

    SELECT SINGLE owner uname FROM z2ui5_utk1 INTO @ls_saved
      WHERE handle01 = @lv_app AND layout = @lv_open
      .
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = ls_saved-owner
                                        exp = `ZZ_OTHER` ).
    cl_abap_unit_assert=>assert_initial( ls_saved-uname ).

  ENDMETHOD.

ENDCLASS.
