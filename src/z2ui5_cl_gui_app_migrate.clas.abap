"! Copies the saved layouts and selection variants of the addons ui-kit
"! replaces - layout-management (Z2UI5_T_11, Z2UI5_T_12) and range-filter
"! (Z2UI5_T_13) - into the tables of ui-kit (Z2UI5_T_UK1, _UK2, _UK3), for an
"! installation that switches. The tables have the same fields. A row whose
"! key is in the new table already stays as it is, nothing is deleted, and a
"! table the system does not have counts as empty - so it can run any number
"! of times. As an app: ?app_start=z2ui5_cl_gui_app_migrate; in code:
"! copy( ).
"! The selection variants of abap-cloud-gui (Z2UI5_T_19) go into Z2UI5_T_UK3
"! as rows of z2ui5_cl_gui_var_store - HANDLE01 the report, HANDLE04
"! SELSCREEN, the payload as it is; a variant whose name is in UK3 already
"! for its report stays as it is. Its ALV layouts (Z2UI5_T_18) go into
"! Z2UI5_T_UK1 and _UK2 as layouts of z2ui5_cl_gui_layo_store - CONTROL
"! ALV, HANDLE01 the report, HANDLE02 the ALV, a row per column.
CLASS z2ui5_cl_gui_app_migrate DEFINITION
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
    "! the selection variants of abap-cloud-gui - Z2UI5_T_19, derived from
    "! the name of target as copy_table( ) does
    CLASS-METHODS copy_variants
      IMPORTING
        target        TYPE any
        suffix_new    TYPE string
        suffix_old    TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_count.

    "! the ALV layouts of abap-cloud-gui - Z2UI5_T_18, derived from the name
    "! of target as copy_table( ) does
    CLASS-METHODS copy_layouts
      IMPORTING
        target        TYPE any
        suffix_new    TYPE string
        suffix_old    TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_count.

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


CLASS z2ui5_cl_gui_app_migrate IMPLEMENTATION.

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
    INSERT copy_variants( target     = ls_variant
                          suffix_new = `_T_UK3`
                          suffix_old = `_T_19` ) INTO TABLE result.
    INSERT copy_layouts( target     = ls_head
                         suffix_new = `_T_UK1`
                         suffix_old = `_T_18` ) INTO TABLE result.

    COMMIT WORK AND WAIT.

  ENDMETHOD.

  METHOD copy_variants.

    TYPES:
      BEGIN OF ty_s_old,
        report     TYPE c LENGTH 30,
        variant    TYPE c LENGTH 40,
        owner      TYPE c LENGTH 12,
        shared     TYPE c LENGTH 1,
        protected  TYPE c LENGTH 1,
        changed_at TYPE timestampl,
        data       TYPE string,
      END OF ty_s_old.
    DATA lt_old TYPE STANDARD TABLE OF ty_s_old WITH DEFAULT KEY.
    DATA ls_new TYPE z2ui5_t_uk3.
    DATA lv_kind TYPE z2ui5_t_uk3-handle04.
    DATA temp1 LIKE LINE OF lt_old.
    DATA lr_old LIKE REF TO temp1.
      DATA lv_uuid TYPE z2ui5_t_uk3-uuid.

    result-target = cl_abap_typedescr=>describe_by_data( target )->get_relative_name( ).
    result-source = replace( val  = result-target
                             sub  = suffix_new
                             with = suffix_old ).

    " the old table is not there when abap-cloud-gui was never installed
    TRY.
        SELECT * FROM (result-source) INTO CORRESPONDING FIELDS OF TABLE lt_old
          ORDER BY PRIMARY KEY
           ##SUBRC_OK.
      CATCH cx_sy_dynamic_osql_error.
        RETURN.
    ENDTRY.
    result-found = lines( lt_old ).

    lv_kind = z2ui5_cl_gui_var_store=>cv_kind.


    LOOP AT lt_old REFERENCE INTO lr_old.
      " a variant of that name is there already - it stays

      SELECT SINGLE uuid FROM z2ui5_t_uk3 INTO lv_uuid
        WHERE handle01 = lr_old->report
          AND handle04 = lv_kind
          AND name     = lr_old->variant
        .
      IF sy-subrc = 0.
        CONTINUE.
      ENDIF.

      CLEAR ls_new.
      ls_new-uuid       = z2ui5_cl_gui_util_context=>uuid_get_c32( ).
      ls_new-classname  = lr_old->report.
      ls_new-handle01   = lr_old->report.
      ls_new-handle04   = lv_kind.
      ls_new-name       = lr_old->variant.
      ls_new-owner      = lr_old->owner.
      ls_new-protected  = lr_old->protected.
      ls_new-changed_at = lr_old->changed_at.
      ls_new-data       = lr_old->data.
      ls_new-descr      = z2ui5_cl_gui_var_store=>variant_of_data( lr_old->data )-text.
      " shared: no user - everyone's; else the owner's
      IF lr_old->shared = abap_false.
        ls_new-uname     = lr_old->owner.
        ls_new-check_usr = abap_true.
      ENDIF.
      INSERT z2ui5_t_uk3 FROM ls_new.
      IF sy-subrc = 0.
        result-copied = result-copied + 1.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD copy_layouts.

    TYPES:
      BEGIN OF ty_s_old,
        report     TYPE c LENGTH 30,
        handle     TYPE c LENGTH 30,
        layout     TYPE c LENGTH 40,
        owner      TYPE c LENGTH 12,
        shared     TYPE c LENGTH 1,
        protected  TYPE c LENGTH 1,
        is_default TYPE c LENGTH 1,
        changed_at TYPE timestampl,
        data       TYPE string,
      END OF ty_s_old.
    DATA lt_old     TYPE STANDARD TABLE OF ty_s_old WITH DEFAULT KEY.
    DATA ls_head    TYPE z2ui5_t_uk1.
    DATA lt_columns TYPE z2ui5_if_gui_layo_store=>ty_t_column.
    DATA lv_control TYPE z2ui5_t_uk1-control.
    DATA temp1 LIKE LINE OF lt_old.
    DATA lr_old LIKE REF TO temp1.
      DATA lv_guid TYPE z2ui5_t_uk1-guid.
      DATA lt_positions TYPE z2ui5_cl_gui_layo_store=>ty_t_position.

    result-target = cl_abap_typedescr=>describe_by_data( target )->get_relative_name( ).
    result-source = replace( val  = result-target
                             sub  = suffix_new
                             with = suffix_old ).

    " the old table is not there when abap-cloud-gui was never installed
    TRY.
        SELECT * FROM (result-source) INTO CORRESPONDING FIELDS OF TABLE lt_old
          ORDER BY PRIMARY KEY
           ##SUBRC_OK.
      CATCH cx_sy_dynamic_osql_error.
        RETURN.
    ENDTRY.
    result-found = lines( lt_old ).

    lv_control = z2ui5_cl_gui_layo_store=>cv_control.


    LOOP AT lt_old REFERENCE INTO lr_old.
      " a layout of that name is there already - it stays

      SELECT SINGLE guid FROM z2ui5_t_uk1 INTO lv_guid
        WHERE control  = lv_control
          AND handle01 = lr_old->report
          AND handle02 = lr_old->handle
          AND layout   = lr_old->layout
        .
      IF sy-subrc = 0.
        CONTINUE.
      ENDIF.
      " the columns of the payload - one that cannot be read is skipped
      CLEAR lt_columns.
      TRY.
          CALL TRANSFORMATION id SOURCE XML lr_old->data
               RESULT layout = lt_columns.
        CATCH cx_root.
          CONTINUE.
      ENDTRY.

      CLEAR ls_head.
      ls_head-guid       = z2ui5_cl_gui_util_context=>uuid_get_c32( ).
      ls_head-control    = lv_control.
      ls_head-handle01   = lr_old->report.
      ls_head-handle02   = lr_old->handle.
      ls_head-layout     = lr_old->layout.
      ls_head-owner      = lr_old->owner.
      ls_head-protected  = lr_old->protected.
      ls_head-def        = lr_old->is_default.
      ls_head-changed_at = lr_old->changed_at.
      " shared: no user - everyone's; else the owner's
      IF lr_old->shared = abap_false.
        ls_head-uname = lr_old->owner.
      ENDIF.
      INSERT z2ui5_t_uk1 FROM ls_head.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      lt_positions = z2ui5_cl_gui_layo_store=>positions_of_columns( guid    = ls_head-guid
                                                                         columns = lt_columns ).
      INSERT z2ui5_t_uk2 FROM TABLE lt_positions.
      result-copied = result-copied + 1.
    ENDLOOP.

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
