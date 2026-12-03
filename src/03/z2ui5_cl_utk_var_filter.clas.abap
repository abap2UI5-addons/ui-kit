CLASS z2ui5_cl_utk_var_filter DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_serializable_object.

    DATA mv_check_popup TYPE abap_bool.

    "! abap_true: the toolbar offers Load and Save of selection variants -
    "! set by factory_by_data( ) and factory_by_name( ), not by
    "! factory_by_filter( ), whose caller keeps the filter itself
    DATA mv_check_variant TYPE abap_bool.

    DATA ms_variant TYPE z2ui5_cl_utk_var_db=>ty_s_db.

    TYPES:
      BEGIN OF ty_s_result,
        tab_name        TYPE string,
        var_name        TYPE string,
        t_filter        TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi,
        check_confirmed TYPE abap_bool,
      END OF ty_s_result.

    DATA ms_result     TYPE ty_s_result.
    DATA mv_popup_name TYPE string.

    TYPES:
      BEGIN OF ty_s_component,
        name             TYPE string,
        visible          TYPE abap_bool,
        check_value_help TYPE abap_bool,
      END OF ty_s_component.

    DATA mt_component TYPE STANDARD TABLE OF ty_s_component WITH DEFAULT KEY.

    TYPES:
      "! the label a field is shown with instead of its name
      BEGIN OF ty_s_label,
        name TYPE string,
        text TYPE string,
      END OF ty_s_label.
    TYPES ty_t_label TYPE STANDARD TABLE OF ty_s_label WITH EMPTY KEY.

    TYPES:
      "! the texts of the select-options - default_texts( ) has the English
      "! ones; title empty: the name of the table (ms_result-tab_name)
      BEGIN OF ty_s_texts,
        title   TYPE string,
        name    TYPE string,
        options TYPE string,
        select  TYPE string,
        clear   TYPE string,
        load    TYPE string,
        save    TYPE string,
      END OF ty_s_texts.

    "! the labels of the fields - a field without one shows its name
    DATA mt_label       TYPE ty_t_label.
    DATA ms_texts       TYPE ty_s_texts.
    "! the texts of the range popup a field opens - empty: its English ones
    DATA ms_range_texts TYPE z2ui5_cl_utk_pop_range=>ty_s_texts.

    "! the select-options of a filter the caller keeps itself; t_label the
    "! labels of its fields, texts and range_texts the texts of the
    "! select-options and of the range popup - an empty one the English one
    CLASS-METHODS factory_by_filter
      IMPORTING
        val             TYPE z2ui5_cl_utk_util_context=>ty_t_filter_multi
        check_popup     TYPE abap_bool OPTIONAL
        t_label         TYPE ty_t_label OPTIONAL
        texts           TYPE ty_s_texts OPTIONAL
        range_texts     TYPE z2ui5_cl_utk_pop_range=>ty_s_texts OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO z2ui5_cl_utk_var_filter.

    "! the English texts of the select-options
    CLASS-METHODS default_texts
      RETURNING
        VALUE(result) TYPE ty_s_texts.

    "! the binding of the name column: an expression binding that shows the
    "! label of the field of a row, else its name; {NAME} without labels
    CLASS-METHODS label_binding
      IMPORTING
        t_label       TYPE ty_t_label
      RETURNING
        VALUE(result) TYPE string.

    "! the label of a field, else its name
    METHODS label
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS factory_by_name
      IMPORTING
        val             TYPE clike
        s_variant       TYPE z2ui5_cl_utk_var_db=>ty_s_db OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO z2ui5_cl_utk_var_filter.

    CLASS-METHODS factory_by_data
      IMPORTING
        val             TYPE any
        s_variant       TYPE z2ui5_cl_utk_var_db=>ty_s_db OPTIONAL
        check_popup     TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(r_result) TYPE REF TO z2ui5_cl_utk_var_filter.

    METHODS result
      RETURNING
        VALUE(result) TYPE ty_s_result.

    METHODS set_output
      IMPORTING
        client TYPE REF TO z2ui5_if_client
        view   TYPE REF TO z2ui5_cl_ui5_view_builder.

    METHODS main
      IMPORTING
        client        TYPE REF TO z2ui5_if_client
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS set_var_default.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS:
      BEGIN OF cs_nav,
        range    TYPE string VALUE `RANGE`,
        var_read TYPE string VALUE `VAR_READ`,
        var_save TYPE string VALUE `VAR_SAVE`,
      END OF cs_nav.

    "! the id of this instance in its nav tags - set on its first popup, kept
    "! in the draft with the instance
    DATA mv_nav_id TYPE string.

    "! the tag of a popup this instance calls: its own id and what for - so
    "! a return is claimed only by the instance that called the popup, and
    "! not by another selection of the host or the host's own popup call
    METHODS nav_tag
      IMPORTING
        kind          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! the texts given, an empty one the English one
    CLASS-METHODS texts_or_default
      IMPORTING
        texts         TYPE ty_s_texts
      RETURNING
        VALUE(result) TYPE ty_s_texts.

    "! the popup this instance called has returned: its result taken over
    METHODS on_nav_back
      IMPORTING
        client TYPE REF TO z2ui5_if_client
        kind   TYPE string.

ENDCLASS.


CLASS z2ui5_cl_utk_var_filter IMPLEMENTATION.

  METHOD factory_by_filter.
    DATA temp1 LIKE LINE OF r_result->ms_result-t_filter.
    DATA lr_filter LIKE REF TO temp1.
      DATA temp2 TYPE z2ui5_cl_utk_var_filter=>ty_s_component.

    CREATE OBJECT r_result.
    r_result->mv_check_popup = check_popup.
    r_result->ms_result-t_filter = val.
    r_result->mt_label = t_label.
    r_result->ms_texts = texts_or_default( texts ).
    r_result->ms_range_texts = range_texts.



    LOOP AT r_result->ms_result-t_filter REFERENCE INTO lr_filter.

      CLEAR temp2.
      temp2-name = lr_filter->name.
      temp2-visible = abap_true.
      INSERT temp2 INTO TABLE r_result->mt_component.
    ENDLOOP.

  ENDMETHOD.

  METHOD default_texts.

    result-name    = `Name`.
    result-options = `Options`.
    result-select  = `Select`.
    result-clear   = `Clear`.
    result-load    = `Load`.
    result-save    = `Save`.

  ENDMETHOD.

  METHOD texts_or_default.

    FIELD-SYMBOLS <text>    TYPE any.
    FIELD-SYMBOLS <default> TYPE any.

    result = texts.
    DATA(ls_default) = default_texts( ).
    DO.
      ASSIGN COMPONENT sy-index OF STRUCTURE result TO <text>.
      IF sy-subrc <> 0.
        EXIT.
      ENDIF.
      ASSIGN COMPONENT sy-index OF STRUCTURE ls_default TO <default>.
      IF <text> IS INITIAL.
        <text> = <default>.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD label_binding.

    IF t_label IS INITIAL.
      result = `{NAME}`.
      RETURN.
    ENDIF.

    " a chain of conditions in an expression binding (UI5 1.28 on): the
    " rows are the filter lines, which carry only the name of the field
    result = `{= `.
    LOOP AT t_label INTO DATA(ls_label).
      DATA(lv_text) = replace( val  = ls_label-text
                               sub  = `\`
                               with = `\\`
                               occ  = 0 ).
      lv_text = replace( val  = lv_text
                         sub  = `'`
                         with = `\'`
                         occ  = 0 ).
      result = |{ result }$\{NAME\} === '{ ls_label-name }' ? '{ lv_text }' : |.
    ENDLOOP.
    result = |{ result }$\{NAME\} \}|.

  ENDMETHOD.

  METHOD label.

    READ TABLE mt_label INTO DATA(ls_label) WITH KEY name = name.
    IF sy-subrc = 0 AND ls_label-text IS NOT INITIAL.
      result = ls_label-text.
    ELSE.
      result = name.
    ENDIF.

  ENDMETHOD.

  METHOD factory_by_data.

    r_result = factory_by_filter( z2ui5_cl_utk_util_context=>filter_get_multi_by_data( val ) ).
    r_result->mv_check_popup = check_popup.
    r_result->mv_check_variant = abap_true.
    r_result->ms_variant = s_variant.
    r_result->set_var_default( ).

  ENDMETHOD.

  METHOD result.
    result = ms_result.
  ENDMETHOD.

  METHOD set_output.

    DATA tab TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA toolbar TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA cells TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA temp3 TYPE string_table.
    DATA temp5 TYPE string_table.
    DATA temp7 TYPE string_table.
    tab = view->ele( `Table`
                    )->a( n = `items` v = client->_bind( ms_result-t_filter ) ).


    toolbar = tab->ele( `headerToolbar`
                      )->ele( `Toolbar` ).

    toolbar->tag( `Title`
        )->a( n = `text` v = COND string( WHEN ms_texts-title IS INITIAL
                                          THEN ms_result-tab_name
                                          ELSE ms_texts-title ) ).
    toolbar->tag( `ToolbarSpacer` ).
    toolbar->tag( `Button`
        )->a( n = `text` v = ms_texts-clear
        )->a( n = `icon` v = `sap-icon://delete`
        )->a( n = `type` v = `Transparent`
        )->a( n = `press` v = client->_event( val = `DELETE_ALL` ) ).

    IF mv_check_variant = abap_true.
      toolbar->tag( `Button`
          )->a( n = `text` v = ms_texts-load
          )->a( n = `icon` v = `sap-icon://download-from-cloud`
          )->a( n = `press` v = client->_event( `BUTTON_LOAD` ) ).
      toolbar->tag( `Button`
          )->a( n = `text` v = ms_texts-save
          )->a( n = `icon` v = `sap-icon://save`
          )->a( n = `press` v = client->_event( `BUTTON_SAVE` ) ).
    ENDIF.

    tab->ele( `columns`
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = ms_texts-name
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = ms_texts-options
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = ms_texts-select
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = ms_texts-clear
        )->end( ).

    cells = tab->ele( `items`
                      )->ele( `ColumnListItem`
                      )->ele( `cells` ).
    cells->tag( `Text`
        )->a( n = `text` v = label_binding( mt_label ) ).

    CLEAR temp3.
    INSERT `${NAME}` INTO TABLE temp3.
    " the tokens are a list inside the row template of the table: a template
    " of its own per row, not shared (else UI5 logs templateShareable)
    cells->ele( `MultiInput`
        )->a( n = `tokens` v = `{ path: 'T_TOKEN', templateShareable: false }`
        )->a( n = `enabled` b = abap_false
        )->a( n = `valueHelpRequest` v = client->_event( val   = `LIST_OPEN`
                                                           t_arg = temp3 )
        )->ele( `tokens`
        )->tag( `Token`
        )->a( n = `key` v = `{KEY}`
        )->a( n = `text` v = `{TEXT}`
        )->a( n = `visible` v = `{VISIBLE}`
        )->a( n = `selected` v = `{SELKZ}`
        )->a( n = `editable` v = `{EDITABLE}` ).

    CLEAR temp5.
    INSERT `${NAME}` INTO TABLE temp5.
    cells->tag( `Button`
        )->a( n = `text` v = ms_texts-select
        )->a( n = `press` v = client->_event( val   = `LIST_OPEN`
                                           t_arg = temp5 ) ).

    CLEAR temp7.
    INSERT `${NAME}` INTO TABLE temp7.
    cells->tag( `Button`
        )->a( n = `icon` v = `sap-icon://delete`
        )->a( n = `type` v = `Transparent`
        )->a( n = `text` v = ms_texts-clear
        )->a( n = `press` v = client->_event( val   = `LIST_DELETE`
                                           t_arg = temp7 ) ).

  ENDMETHOD.

  METHOD main.
      DATA lv_tag TYPE string.
      DATA lv_prefix TYPE string.
        FIELD-SYMBOLS <ls_open> TYPE z2ui5_cl_utk_util_context=>ty_s_filter_multi.
        FIELD-SYMBOLS <ls_filter> TYPE z2ui5_cl_utk_util_context=>ty_s_filter_multi.
        DATA lo_popup3 TYPE REF TO z2ui5_cl_utk_var_pop_read.
        DATA lo_popup4 TYPE REF TO z2ui5_cl_utk_var_pop_save.
        DATA temp9 LIKE LINE OF ms_result-t_filter.
        DATA lr_sql LIKE REF TO temp9.

    result = abap_true.

    " only the return of a popup THIS instance called (its nav tag): a host
    " with two selections, or one that opens a range or variant popup
    " itself, keeps its own returns. Handled on cancel too: the caller has
    " to display its view again, and the popup's events must not reach it
    IF client->check_on_nav_back( ) = abap_true AND mv_nav_id IS NOT INITIAL.

      lv_tag = client->get_nav_tag( ).

      lv_prefix = |{ mv_nav_id }_|.
      IF strlen( lv_tag ) > strlen( lv_prefix ) AND lv_tag CP |{ lv_prefix }*|.
        on_nav_back( client = client
                     kind   = substring( val = lv_tag
                                         off = strlen( lv_prefix ) ) ).
        RETURN.
      ENDIF.
    ENDIF.

    CASE client->get( )-event.

      WHEN `LIST_OPEN`.
        " the name comes from the client - an unknown one is ignored instead
        " of raising CX_SY_ITAB_LINE_NOT_FOUND

        READ TABLE ms_result-t_filter WITH KEY name = client->get_event_arg( 1 ) ASSIGNING <ls_open>.
        IF <ls_open> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        mv_popup_name = <ls_open>-name.
        client->nav_app_call( app = z2ui5_cl_utk_pop_range=>factory(
                                        t_range = <ls_open>-t_range
                                        setting = VALUE #( title = label( <ls_open>-name ) )
                                        texts   = ms_range_texts )
                              tag = nav_tag( cs_nav-range ) ).

      WHEN `LIST_DELETE`.
        mv_popup_name = client->get_event_arg( 1 ).
        " a field symbol, not CLEAR itab[ ... ]-component: the 702 downport
        " cannot rewrite that

        READ TABLE ms_result-t_filter WITH KEY name = mv_popup_name ASSIGNING <ls_filter>.
        IF <ls_filter> IS ASSIGNED.
          CLEAR <ls_filter>-t_range.
          CLEAR <ls_filter>-t_token.
        ENDIF.

      WHEN `BUTTON_LOAD`.

        lo_popup3 = z2ui5_cl_utk_var_pop_read=>factory( var_check_user = abap_true
                                                              var_handle1    = ms_variant-handle01
                                                              var_handle2    = ms_variant-handle02
                                                              var_handle3    = ms_variant-handle03 ).
        client->nav_app_call( app = lo_popup3
                              tag = nav_tag( cs_nav-var_read ) ).

      WHEN `BUTTON_SAVE`.

        lo_popup4 = z2ui5_cl_utk_var_pop_save=>factory( val            = ms_result
                                                              var_check_user = abap_true
                                                              var_handle1    = ms_variant-handle01
                                                              var_handle2    = ms_variant-handle02
                                                              var_handle3    = ms_variant-handle03 ).
        client->nav_app_call( app = lo_popup4
                              tag = nav_tag( cs_nav-var_save ) ).

      WHEN `DELETE_ALL`.


        LOOP AT ms_result-t_filter REFERENCE INTO lr_sql.
          CLEAR lr_sql->t_token.
          CLEAR lr_sql->t_range.
        ENDLOOP.

      WHEN OTHERS.
        result = abap_false.

    ENDCASE.

  ENDMETHOD.

  METHOD factory_by_name.

    r_result = factory_by_data( val       = z2ui5_cl_utk_util_context=>rtti_create_tab_by_name( val )
                                s_variant = s_variant ).
    r_result->ms_result-tab_name = val.

  ENDMETHOD.

  METHOD nav_tag.

    IF mv_nav_id IS INITIAL.
      mv_nav_id = z2ui5_cl_utk_util_context=>uuid_get_c32( ).
    ENDIF.
    result = |{ mv_nav_id }_{ kind }|.

  ENDMETHOD.

  METHOD on_nav_back.

    FIELD-SYMBOLS <tab> TYPE z2ui5_cl_utk_util_context=>ty_s_filter_multi.

    " the popup once - get_app_prev( ) loads and parses its draft
    DATA li_prev TYPE REF TO z2ui5_if_app.
    DATA temp10 TYPE REF TO z2ui5_cl_utk_pop_range.
    DATA temp11 TYPE abap_bool.
    DATA temp1 TYPE REF TO z2ui5_cl_utk_var_pop_read.
    DATA temp2 TYPE abap_bool.
      DATA temp12 TYPE REF TO z2ui5_cl_utk_pop_range.
      DATA ls_range TYPE z2ui5_cl_utk_pop_range=>ty_s_result.
      DATA temp15 TYPE REF TO z2ui5_cl_utk_var_pop_read.
      DATA ls_value TYPE z2ui5_cl_utk_var_pop_read=>ty_s_result.
      DATA ls_result LIKE ms_result.
    li_prev = client->get_app_prev( ).



    TRY.
        temp10 ?= li_prev.
        temp11 = boolc( temp10 IS BOUND ).
      CATCH cx_sy_move_cast_error.
        temp11 = abap_false.
    ENDTRY.


    TRY.
        temp1 ?= li_prev.
        temp2 = boolc( temp1 IS BOUND ).
      CATCH cx_sy_move_cast_error.
        temp2 = abap_false.
    ENDTRY.
    IF kind = cs_nav-range AND temp11 = abap_true.

      temp12 ?= li_prev.

      ls_range = temp12->result( ).
      IF ls_range-check_confirmed = abap_true.
        READ TABLE ms_result-t_filter WITH KEY name = mv_popup_name ASSIGNING <tab>.
        IF <tab> IS ASSIGNED.
          <tab>-t_range = ls_range-t_range.
          <tab>-t_token = z2ui5_cl_utk_util_context=>filter_get_token_t_by_range_t( <tab>-t_range ).
        ENDIF.
      ENDIF.

    ELSEIF kind = cs_nav-var_read AND temp2 = abap_true.

      temp15 ?= li_prev.

      ls_value = temp15->result( ).
      IF ls_value-check_confirmed = abap_true.
        " parsed into a copy - a parse that fails halfway must not leave
        " the selection half overwritten
        ls_result = ms_result.
        TRY.
            z2ui5_cl_utk_util_context=>xml_parse( EXPORTING xml = ls_value-s_variant-data
                                             IMPORTING any = ls_result ).
            ms_result = ls_result.
          CATCH cx_root ##NO_HANDLER.
            " a variant that no longer fits the selection - the selection stays
        ENDTRY.
      ENDIF.

    ENDIF.
    " the save popup has stored its variant itself - nothing to take over

  ENDMETHOD.

  METHOD set_var_default.

    DATA ls_default TYPE z2ui5_cl_utk_var_db=>ty_s_db.
      DATA ls_result LIKE ms_result.
    ls_default = z2ui5_cl_utk_var_db=>db_read_default( ms_variant ).

    IF ls_default-data IS NOT INITIAL.
      " a default saved for an older shape of the selection no longer
      " parses (xml_parse raises) - the selection the caller handed in stays

      ls_result = ms_result.
      TRY.
          z2ui5_cl_utk_util_context=>xml_parse( EXPORTING xml = ls_default-data
                                           IMPORTING any = ls_result ).
          ms_result = ls_result.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
