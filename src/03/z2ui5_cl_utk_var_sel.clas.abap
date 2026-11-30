"! The selection framework: a selection key names a data source - a class of
"! z2ui5_if_utk_var_source - and one of its variants (z2ui5_cl_utk_var_store,
"! app the class of the source). run( ) reads the variant, resolves its
"! dynamic dates and hands its filters to the source: a list, a tile or a
"! job selects its data by the key alone, and what is selected changes with
"! the variant, not with code. The keys are central rows of Z2UI5_UTK1
"! (CONTROL SELECTION, through z2ui5_cl_utk_layo_db) and are transported
"! like the variants; z2ui5_cl_utk_var_pop_edit maintains the variants.
CLASS z2ui5_cl_utk_var_sel DEFINITION PUBLIC FINAL CREATE PRIVATE.

  PUBLIC SECTION.

    TYPES:
      "! a selection key
      BEGIN OF ty_s_key,
        "! the key - at most 40 characters
        key     TYPE string,
        "! the class of the data source
        source  TYPE string,
        "! the variant of the source - empty: no restriction
        variant TYPE string,
        text    TYPE string,
      END OF ty_s_key.
    TYPES ty_t_key TYPE STANDARD TABLE OF ty_s_key WITH DEFAULT KEY.

    "! saves the key - a key that exists is replaced
    CLASS-METHODS save
      IMPORTING
        !key TYPE ty_s_key
      RAISING
        z2ui5_cx_utk_util_error.

    "! the key - initial when there is none
    CLASS-METHODS read
      IMPORTING
        !key          TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_key.

    "! every key, by key
    CLASS-METHODS keys
      RETURNING
        VALUE(result) TYPE ty_t_key.

    CLASS-METHODS delete
      IMPORTING
        !key TYPE clike.

    "! the key into the transport request - its variant goes with
    "! z2ui5_cl_utk_var_store=>transport( )
    CLASS-METHODS transport
      IMPORTING
        !key      TYPE clike
        transport TYPE z2ui5_cl_utk_util_context=>ty_s_transport
        iv_commit TYPE abap_bool DEFAULT abap_true
      RAISING
        z2ui5_cx_utk_util_error.

    "! the data of the key: its source, created by the name of its class,
    "! asked with its variant
    CLASS-METHODS run
      IMPORTING
        !key          TYPE clike
        count_only    TYPE abap_bool DEFAULT abap_false
        today         TYPE d OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_if_utk_var_source=>ty_s_data
      RAISING
        z2ui5_cx_utk_util_error.

    "! the data of a source at hand for one of its variants - empty variant:
    "! no restriction
    CLASS-METHODS run_variant
      IMPORTING
        !source       TYPE REF TO z2ui5_if_utk_var_source
        variant       TYPE clike OPTIONAL
        count_only    TYPE abap_bool DEFAULT abap_false
        today         TYPE d OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_if_utk_var_source=>ty_s_data
      RAISING
        z2ui5_cx_utk_util_error.

    "! what a source is asked for the values of a variant: the main filter
    "! and the further blocks
    CLASS-METHODS selection_of_values
      IMPORTING
        !values       TYPE z2ui5_cl_utk_var_store=>ty_t_value
        count_only    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE z2ui5_if_utk_var_source=>ty_s_selection.

    "! the app under which the variants of a source are kept - the name of
    "! its class
    CLASS-METHODS app_of_source
      IMPORTING
        !source       TYPE REF TO z2ui5_if_utk_var_source
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    "! the row of the key - initial when there is none
    CLASS-METHODS head_read
      IMPORTING
        !key          TYPE clike
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_layo_db=>ty_s_head.

ENDCLASS.


CLASS z2ui5_cl_utk_var_sel IMPLEMENTATION.

  METHOD head_read.

    DATA lt_head TYPE z2ui5_cl_utk_layo_db=>ty_t_head.

    lt_head = z2ui5_cl_utk_layo_db=>select(
        control = VALUE #( ( sign = `I` option = `EQ` low = z2ui5_cl_utk_layo_db=>cv_control_selection ) )
        layout  = VALUE #( ( sign = `I` option = `EQ` low = to_upper( key ) ) ) ).
    READ TABLE lt_head INTO result INDEX 1.

  ENDMETHOD.

  METHOD save.

    DATA ls_head TYPE z2ui5_cl_utk_layo_db=>ty_s_head.

    IF key-key IS INITIAL OR strlen( key-key ) > 40.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `A selection key has 1 to 40 characters`.
    ENDIF.
    IF key-source IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |Selection key { key-key } has no data source|.
    ENDIF.

    ls_head = head_read( key-key ).
    IF ls_head IS INITIAL.
      ls_head-guid    = z2ui5_cl_utk_util_context=>uuid_get_c32( ).
      ls_head-control = z2ui5_cl_utk_layo_db=>cv_control_selection.
      ls_head-layout  = to_upper( key-key ).
      ls_head-owner   = sy-uname.
    ENDIF.
    ls_head-handle01 = to_upper( key-source ).
    ls_head-handle02 = key-variant.
    ls_head-descr    = key-text.
    GET TIME STAMP FIELD ls_head-changed_at.

    z2ui5_cl_utk_layo_db=>save( ls_head ).
    COMMIT WORK.

  ENDMETHOD.

  METHOD read.

    DATA ls_head TYPE z2ui5_cl_utk_layo_db=>ty_s_head.

    ls_head = head_read( key ).
    IF ls_head IS INITIAL.
      RETURN.
    ENDIF.
    result-key     = ls_head-layout.
    result-source  = ls_head-handle01.
    result-variant = ls_head-handle02.
    result-text    = ls_head-descr.

  ENDMETHOD.

  METHOD keys.

    DATA lt_head TYPE z2ui5_cl_utk_layo_db=>ty_t_head.
    DATA ls_head LIKE LINE OF lt_head.
    DATA ls_key  TYPE ty_s_key.

    lt_head = z2ui5_cl_utk_layo_db=>select(
        control = VALUE #( ( sign = `I` option = `EQ` low = z2ui5_cl_utk_layo_db=>cv_control_selection ) ) ).
    LOOP AT lt_head INTO ls_head.
      ls_key-key     = ls_head-layout.
      ls_key-source  = ls_head-handle01.
      ls_key-variant = ls_head-handle02.
      ls_key-text    = ls_head-descr.
      INSERT ls_key INTO TABLE result.
    ENDLOOP.
    SORT result BY key.

  ENDMETHOD.

  METHOD delete.

    DATA ls_head TYPE z2ui5_cl_utk_layo_db=>ty_s_head.

    ls_head = head_read( key ).
    IF ls_head IS INITIAL.
      RETURN.
    ENDIF.
    z2ui5_cl_utk_layo_db=>delete( ls_head-guid ).
    COMMIT WORK.

  ENDMETHOD.

  METHOD transport.

    DATA ls_head TYPE z2ui5_cl_utk_layo_db=>ty_s_head.

    ls_head = head_read( key ).
    IF ls_head IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |Selection key { key } not found|.
    ENDIF.
    z2ui5_cl_utk_layo_db=>add_to_transport( guid      = ls_head-guid
                                            transport = transport
                                            iv_commit = iv_commit ).

  ENDMETHOD.

  METHOD run.

    DATA ls_key    TYPE ty_s_key.
    DATA lo_source TYPE REF TO z2ui5_if_utk_var_source.
    DATA lx        TYPE REF TO cx_root.

    ls_key = read( key ).
    IF ls_key IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |Selection key { key } not found|.
    ENDIF.

    TRY.
        CREATE OBJECT lo_source TYPE (ls_key-source).
      CATCH cx_root INTO lx.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |Data source { ls_key-source } of selection key { key } cannot be created: { lx->get_text( ) }|.
    ENDTRY.

    result = run_variant( source     = lo_source
                          variant    = ls_key-variant
                          count_only = count_only
                          today      = today ).

  ENDMETHOD.

  METHOD run_variant.

    DATA ls_variant   TYPE z2ui5_cl_utk_var_store=>ty_s_variant.
    DATA ls_selection TYPE z2ui5_if_utk_var_source=>ty_s_selection.

    IF variant IS NOT INITIAL.
      ls_variant = z2ui5_cl_utk_var_store=>factory( )->read( app   = app_of_source( source )
                                                            name  = variant
                                                            today = today ).
      IF ls_variant IS INITIAL.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |Variant { variant } of { app_of_source( source ) } not found|.
      ENDIF.
    ENDIF.

    ls_selection = selection_of_values( values     = ls_variant-values
                                        count_only = count_only ).
    result = source->read( ls_selection ).

  ENDMETHOD.

  METHOD selection_of_values.

    DATA ls_value TYPE z2ui5_cl_utk_var_store=>ty_s_value.
    DATA ls_block TYPE z2ui5_if_utk_var_source=>ty_s_block.

    result-count_only = count_only.
    result-filter     = z2ui5_cl_utk_var_store=>filter_of_values( values ).

    LOOP AT values INTO ls_value WHERE block > 0.
      IF line_exists( result-blocks[ block = ls_value-block ] ).
        CONTINUE.
      ENDIF.
      CLEAR ls_block.
      ls_block-block  = ls_value-block.
      ls_block-filter = z2ui5_cl_utk_var_store=>filter_of_values( values = values
                                                                  block  = ls_value-block ).
      INSERT ls_block INTO TABLE result-blocks.
    ENDLOOP.
    SORT result-blocks BY block.

  ENDMETHOD.

  METHOD app_of_source.

    result = to_upper( z2ui5_cl_utk_util_context=>rtti_get_classname_by_ref( source ) ).

  ENDMETHOD.

ENDCLASS.
