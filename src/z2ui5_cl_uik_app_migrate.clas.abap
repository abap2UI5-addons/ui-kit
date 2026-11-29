"! Copies the saved layouts and selection variants of the addons ui-kit
"! replaces - layout-management (Z2UI5_T_11, Z2UI5_T_12) and range-filter
"! (Z2UI5_T_13) - into the tables of ui-kit (Z2UI5_T_UK1, _UK2, _UK3), for an
"! installation that switches. The tables have the same fields. A row whose
"! key is in the new table already stays as it is, nothing is deleted, and a
"! table the system does not have counts as empty - so it can run any number
"! of times. As an app: ?app_start=z2ui5_cl_uik_app_migrate; in code:
"! copy( ).
CLASS z2ui5_cl_uik_app_migrate DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    TYPES:
      BEGIN OF ty_s_count,
        source TYPE string,
        target TYPE string,
        found  TYPE i,
        copied TYPE i,
      END OF ty_s_count.
    TYPES ty_t_count TYPE STANDARD TABLE OF ty_s_count WITH DEFAULT KEY.

    "! the rows of each old table, and how many of them were copied
    DATA mt_count TYPE ty_t_count.

    "! Copies the three tables, one COMMIT for all of them.
    CLASS-METHODS copy
      RETURNING
        VALUE(result) TYPE ty_t_count.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS view_display.

  PRIVATE SECTION.
    "! one table: the old name is the new one with suffix old instead of
    "! suffix new - derived, not written out, so a namespace rename of the
    "! installation renames both
    CLASS-METHODS copy_table
      IMPORTING
        target        TYPE any
        suffix_new    TYPE string
        suffix_old    TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_count.

ENDCLASS.


CLASS z2ui5_cl_uik_app_migrate IMPLEMENTATION.

  METHOD copy.

    DATA ls_head     TYPE z2ui5_t_uk1.
    DATA ls_position TYPE z2ui5_t_uk2.
    DATA ls_variant  TYPE z2ui5_t_uk3.

    INSERT copy_table( target     = ls_head
                       suffix_new = `_T_UK1`
                       suffix_old = `_T_11` ) INTO TABLE result.
    INSERT copy_table( target     = ls_position
                       suffix_new = `_T_UK2`
                       suffix_old = `_T_12` ) INTO TABLE result.
    INSERT copy_table( target     = ls_variant
                       suffix_new = `_T_UK3`
                       suffix_old = `_T_13` ) INTO TABLE result.

    COMMIT WORK AND WAIT.

  ENDMETHOD.

  METHOD copy_table.

    DATA lr_rows TYPE REF TO data.

    FIELD-SYMBOLS <rows> TYPE STANDARD TABLE.

    result-target = cl_abap_typedescr=>describe_by_data( target )->get_relative_name( ).
    result-source = replace( val  = result-target
                             sub  = suffix_new
                             with = suffix_old ).

    CREATE DATA lr_rows TYPE STANDARD TABLE OF (result-target) WITH DEFAULT KEY.
    ASSIGN lr_rows->* TO <rows>.

    " the old table is not there when its addon was never installed
    TRY.
        SELECT * FROM (result-source) INTO CORRESPONDING FIELDS OF TABLE <rows>
          ORDER BY PRIMARY KEY
           ##SUBRC_OK.
      CATCH cx_sy_dynamic_osql_error.
        RETURN.
    ENDTRY.

    result-found = lines( <rows> ).
    IF <rows> IS INITIAL.
      RETURN.
    ENDIF.

    " a key that is there already stays - sy-subrc 4 then, by design
    INSERT (result-target) FROM TABLE <rows> ACCEPTING DUPLICATE KEYS ##SUBRC_OK.
    result-copied = sy-dbcnt.

  ENDMETHOD.

  METHOD z2ui5_if_app~main.
            DATA lx_error TYPE REF TO cx_root.

    me->client = client.

    IF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ENDIF.

    CASE client->get_event( ).
      WHEN `COPY`.
        TRY.
            mt_count = copy( ).
            client->message_toast_display( `Copied - the old tables are unchanged` ).

          CATCH cx_root INTO lx_error.
            client->message_box_display( text = lx_error->get_text( )
                                         type = `error` ).
        ENDTRY.
      WHEN `BACK`.
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA table TYPE REF TO z2ui5_cl_ui5_view_builder.
    view = z2ui5_cl_ui5_view_builder=>factory(
                     )->ele( n = `View` ns = `mvc`
                     )->a( n = `xmlns` v = `sap.m`
                     )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc`
                     )->a( n = `displayBlock` v = `true`
                     )->a( n = `height` v = `100%` ).


    page = view->ele( `Page`
                     )->a( n = `title` v = `ui-kit - copy layouts and selection variants`
                     )->a( n = `navButtonPress` v = client->_event( `BACK` )
                     )->a( n = `showNavButton` b = client->check_app_prev_stack( ) ).

    page->tag( `MessageStrip`
        )->a( n = `text` v = `Copies the saved layouts of layout-management and the selection variants of range-filter into the tables of ui-kit. Rows that are there already stay, nothing is deleted.`
        )->a( n = `type` v = `Information`
        )->a( n = `showIcon` b = abap_true
        )->a( n = `class` v = `sapUiSmallMargin` ).


    table = page->ele( `Table`
                      )->a( n = `items` v = client->_bind( mt_count ) ).
    table->ele( `columns`
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `From`
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `To`
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Rows found`
        )->end(
        )->ele( `Column`
        )->tag( `Text`
        )->a( n = `text` v = `Rows copied` ).
    table->ele( `items`
        )->ele( `ColumnListItem`
        )->ele( `cells`
        )->tag( `Text`
        )->a( n = `text` v = `{SOURCE}`
        )->tag( `Text`
        )->a( n = `text` v = `{TARGET}`
        )->tag( `Text`
        )->a( n = `text` v = `{FOUND}`
        )->tag( `Text`
        )->a( n = `text` v = `{COPIED}` ).

    page->ele( `footer`
        )->ele( `OverflowToolbar`
        )->tag( `ToolbarSpacer`
        )->tag( `Button`
        )->a( n = `text` v = `Copy`
        )->a( n = `type` v = `Emphasized`
        )->a( n = `press` v = client->_event( `COPY` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
