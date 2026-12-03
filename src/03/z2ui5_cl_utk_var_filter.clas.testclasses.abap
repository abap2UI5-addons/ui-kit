" the labels and texts of the select-options - no client, no database
CLASS ltcl_test DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS without_labels FOR TESTING.
    METHODS labels_bound FOR TESTING.
    METHODS label_escaped FOR TESTING.
    METHODS texts_completed FOR TESTING.
    METHODS label_of_field FOR TESTING.
ENDCLASS.


CLASS ltcl_test IMPLEMENTATION.

  METHOD without_labels.

    cl_abap_unit_assert=>assert_equals( exp = `{NAME}`
                                        act = z2ui5_cl_utk_var_filter=>label_binding( VALUE #( ) ) ).

  ENDMETHOD.

  METHOD labels_bound.

    DATA(lv_binding) = z2ui5_cl_utk_var_filter=>label_binding(
                           VALUE #( ( name = `MATNR` text = `Material` )
                                    ( name = `WERKS` text = `Plant` ) ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = `{= ${NAME} === 'MATNR' ? 'Material' : ${NAME} === 'WERKS' ? 'Plant' : ${NAME} }`
        act = lv_binding ).

  ENDMETHOD.

  METHOD label_escaped.

    DATA(lv_binding) = z2ui5_cl_utk_var_filter=>label_binding(
                           VALUE #( ( name = `KUNNR` text = `Customer's no.` ) ) ).

    cl_abap_unit_assert=>assert_char_cp( exp = `*'Customer\'s no.'*`
                                         act = lv_binding ).

  ENDMETHOD.

  METHOD texts_completed.

    DATA(lo_filter) = z2ui5_cl_utk_var_filter=>factory_by_filter(
                          val   = VALUE #( ( name = `MATNR` ) )
                          texts = VALUE #( title = `Selection` clear = `Reset` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `Selection`
                                        act = lo_filter->ms_texts-title ).
    cl_abap_unit_assert=>assert_equals( exp = `Reset`
                                        act = lo_filter->ms_texts-clear ).
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_utk_var_filter=>default_texts( )-select
                                        act = lo_filter->ms_texts-select ).

  ENDMETHOD.

  METHOD label_of_field.

    DATA(lo_filter) = z2ui5_cl_utk_var_filter=>factory_by_filter(
                          val     = VALUE #( ( name = `MATNR` ) ( name = `WERKS` ) )
                          t_label = VALUE #( ( name = `MATNR` text = `Material` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `Material`
                                        act = lo_filter->label( `MATNR` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `WERKS`
                                        act = lo_filter->label( `WERKS` ) ).

  ENDMETHOD.

ENDCLASS.
