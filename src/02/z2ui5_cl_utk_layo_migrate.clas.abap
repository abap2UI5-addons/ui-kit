"! One-off: takes the saved layouts over from the tables of the former
"! layout addon - the heads from table T_11, their columns from T_12, both
"! named with the prefix of this installation (the prefix of Z2UI5_UTK1) -
"! into Z2UI5_UTK1. Every layout of every user and app, its guid, name,
"! control, handles, screen format, description, default flag and user
"! kept, its owner the user. The old tables stay as they are; a layout
"! whose guid is in Z2UI5_UTK1 already is skipped, so a second run takes
"! nothing over. This app is the only place that reads the old tables:
"! start it once (?app_start=z2ui5_cl_utk_layo_migrate), press Take over.
CLASS z2ui5_cl_utk_layo_migrate DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    TYPES:
      "! what take_over( ) did
      BEGIN OF ty_s_result,
        "! layouts in the old tables
        found   TYPE i,
        "! taken over
        copied  TYPE i,
        "! there already - taken over before
        skipped TYPE i,
      END OF ty_s_result.

    "! Takes the old layouts over. Neither commits nor rolls back - the
    "! caller does. Raises when the old tables do not exist or the database
    "! refuses the write.
    "! @parameter simulate | abap_true: only counts, writes nothing
    CLASS-METHODS take_over
      IMPORTING
        simulate      TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE ty_s_result
      RAISING
        z2ui5_cx_utk_util_error.

    "! The layouts of the old tables as rows of Z2UI5_UTK1, their columns in
    "! DATA - old_heads lines of the old head table, old_positions lines of
    "! the old column table (the fields by name)
    CLASS-METHODS heads_of_old
      IMPORTING
        old_heads     TYPE STANDARD TABLE
        old_positions TYPE STANDARD TABLE
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_layo_db=>ty_t_head.

    DATA mv_text TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS view_display.
    METHODS count.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_utk_layo_migrate IMPLEMENTATION.

  METHOD take_over.

    DATA ls_utk1      TYPE z2ui5_cl_utk_layo_db=>ty_s_head.
    DATA lv_prefix    TYPE string.
    DATA lv_head_tab  TYPE string.
    DATA lv_pos_tab   TYPE string.
    DATA lr_heads     TYPE REF TO data.
    DATA lr_positions TYPE REF TO data.
    DATA lt_new       TYPE z2ui5_cl_utk_layo_db=>ty_t_head.
    DATA ls_new       TYPE z2ui5_cl_utk_layo_db=>ty_s_head.
    DATA lt_take      TYPE z2ui5_cl_utk_layo_db=>ty_t_head.
    DATA lt_exist     TYPE z2ui5_cl_utk_layo_db=>ty_t_head.
    DATA lx           TYPE REF TO cx_root.
    FIELD-SYMBOLS <heads>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <positions> TYPE STANDARD TABLE.

    " the old tables carry the prefix of this installation - the name of the
    " new table up to UTK1, so a renamed installation finds its own
    lv_prefix = cl_abap_typedescr=>describe_by_data( ls_utk1 )->get_relative_name( ).
    lv_prefix = substring_before( val = lv_prefix
                                  sub = `UTK1` ).
    lv_head_tab = |{ lv_prefix }T_11|.
    lv_pos_tab  = |{ lv_prefix }T_12|.

    TRY.
        CREATE DATA lr_heads TYPE STANDARD TABLE OF (lv_head_tab) WITH EMPTY KEY.
        CREATE DATA lr_positions TYPE STANDARD TABLE OF (lv_pos_tab) WITH EMPTY KEY.
      CATCH cx_root INTO lx.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |No old layouts - the tables { lv_head_tab } and { lv_pos_tab } do not exist|.
    ENDTRY.
    ASSIGN lr_heads->* TO <heads>.
    ASSIGN lr_positions->* TO <positions>.

    TRY.
        SELECT * FROM (lv_head_tab) INTO TABLE <heads> ##SUBRC_OK.
        SELECT * FROM (lv_pos_tab) INTO TABLE <positions> ##SUBRC_OK.
      CATCH cx_root INTO lx.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |The old layouts cannot be read: { lx->get_text( ) }|.
    ENDTRY.

    result-found = lines( <heads> ).
    IF result-found = 0.
      RETURN.
    ENDIF.

    lt_new = heads_of_old( old_heads     = <heads>
                           old_positions = <positions> ).
    lt_exist = z2ui5_cl_utk_layo_db=>select( variants = abap_true ).
    SORT lt_exist BY guid.
    LOOP AT lt_new INTO ls_new.
      READ TABLE lt_exist WITH KEY guid = ls_new-guid BINARY SEARCH TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        result-skipped = result-skipped + 1.
        CONTINUE.
      ENDIF.
      INSERT ls_new INTO TABLE lt_take.
    ENDLOOP.

    result-copied = lines( lt_take ).
    IF lt_take IS INITIAL OR simulate = abap_true.
      RETURN.
    ENDIF.
    z2ui5_cl_utk_layo_db=>insert( lt_take ).

  ENDMETHOD.

  METHOD heads_of_old.

    DATA ls_head     TYPE z2ui5_cl_utk_layo_db=>ty_s_head.
    DATA lt_position TYPE z2ui5_cl_utk_layo_db=>ty_t_position.
    DATA ls_position TYPE z2ui5_cl_utk_layo_db=>ty_s_position.
    DATA lv_now      TYPE timestampl.
    FIELD-SYMBOLS <old>  TYPE any.
    FIELD-SYMBOLS <pos>  TYPE any.
    FIELD-SYMBOLS <guid> TYPE any.

    GET TIME STAMP FIELD lv_now.

    LOOP AT old_heads ASSIGNING <old>.
      CLEAR: ls_head, lt_position.
      MOVE-CORRESPONDING <old> TO ls_head.
      IF ls_head-guid IS INITIAL.
        CONTINUE.
      ENDIF.
      " the old table knows no owner: the user the layout belongs to - a
      " shared layout (no user) the user who takes it over
      ls_head-owner = ls_head-uname.
      IF ls_head-owner IS INITIAL.
        ls_head-owner = sy-uname.
      ENDIF.
      ls_head-protected  = abap_false.
      ls_head-changed_at = lv_now.

      LOOP AT old_positions ASSIGNING <pos>.
        ASSIGN COMPONENT `GUID` OF STRUCTURE <pos> TO <guid>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        IF <guid> <> ls_head-guid.
          CONTINUE.
        ENDIF.
        CLEAR ls_position.
        MOVE-CORRESPONDING <pos> TO ls_position.
        INSERT ls_position INTO TABLE lt_position.
      ENDLOOP.
      SORT lt_position BY sequence.

      ls_head-data = z2ui5_cl_utk_layo_db=>data_of_positions( lt_position ).
      INSERT ls_head INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD z2ui5_if_app~main.

    DATA ls_result TYPE ty_s_result.
    DATA lx        TYPE REF TO z2ui5_cx_utk_util_error.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      count( ).
      view_display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.

      WHEN `TAKE_OVER`.
        TRY.
            ls_result = take_over( ).
            COMMIT WORK AND WAIT.
            client->message_box_display( |{ ls_result-copied } layouts taken over, { ls_result-skipped } already there| ).
          CATCH z2ui5_cx_utk_util_error INTO lx.
            ROLLBACK WORK.
            client->message_box_display( text = lx->get_text( )
                                         type = `error` ).
        ENDTRY.
        count( ).
        view_display( ).

      WHEN `BACK`.
        client->nav_app_leave( ).

    ENDCASE.

  ENDMETHOD.

  METHOD count.

    DATA ls_result TYPE ty_s_result.
    DATA lx        TYPE REF TO z2ui5_cx_utk_util_error.

    TRY.
        ls_result = take_over( abap_true ).
        mv_text = |The old tables hold { ls_result-found } layouts: { ls_result-copied } to take over, { ls_result-skipped } taken over already.|.
      CATCH z2ui5_cx_utk_util_error INTO lx.
        mv_text = lx->get_text( ).
    ENDTRY.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.

    view = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    page = view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `Take over the old layouts`
            )->a( n = `navButtonPress` v = client->_event( `BACK` )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( ) ).

    page->ele( `VBox`
        )->a( n = `class` v = `sapUiSmallMargin`
        )->tag( `Text`
        )->a( n = `text` t = `Once: the saved layouts of the former layout addon - every user and app - into the table of ui-toolkit. The old tables stay as they are; a layout taken over before is skipped.`
        )->tag( `MessageStrip`
        )->a( n = `text`  v = client->_bind( mv_text )
        )->a( n = `class` v = `sapUiSmallMarginTop`
        )->tag( `Button`
        )->a( n = `text`  v = `Take over`
        )->a( n = `type`  v = `Emphasized`
        )->a( n = `icon`  v = `sap-icon://download`
        )->a( n = `class` v = `sapUiSmallMarginTop`
        )->a( n = `press` v = client->_event( `TAKE_OVER` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
