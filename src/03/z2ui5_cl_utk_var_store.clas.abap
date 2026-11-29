"! Selection variants on the server - kept in table Z2UI5_UTK1 through
"! z2ui5_cl_utk_layo_db (CONTROL VARIANT), one namespace per app as in the
"! classic variant maintenance (HANDLE01 the app, HANDLE04 cv_kind). A variant belongs to the user who saved it
"! first; shared it is seen by every user, protected only its owner changes
"! or deletes it, private nobody else touches it. The texts of its refusals
"! are set with factory( texts ). Another store - another table, a RAP
"! business object - inherits from this class and redefines load( ), save( ),
"! delete( ) and check_sharing( ).
CLASS z2ui5_cl_utk_var_store DEFINITION PUBLIC CREATE PUBLIC.

  PUBLIC SECTION.
    " travels in the draft of the app that keeps it
    INTERFACES if_serializable_object.

    CONSTANTS:
      BEGIN OF cs_kind,
        parameter     TYPE string VALUE `P`,
        select_option TYPE string VALUE `S`,
      END OF cs_kind.

    TYPES:
      "! one value of a variant: a parameter has one line with its value in
      "! low, a select-option one line per range line - and one line without
      "! sign when it is empty, so that loading the variant clears it
      BEGIN OF ty_s_value,
        name         TYPE string,
        kind         TYPE string,
        sign         TYPE string,
        option       TYPE string,
        low          TYPE string,
        high         TYPE string,
        " a dynamic date (TODAY, TODAY-3, MONTH_START, ...) - resolved into
        " low and high by the app whenever the variant is loaded
        dynamic      TYPE string,
        dynamic_high TYPE string,
      END OF ty_s_value.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_variant,
        name      TYPE string,
        text      TYPE string,
        values    TYPE ty_t_value,
        " shared: other users see the variant, protected: only the owner
        " changes or deletes it
        shared    TYPE abap_bool,
        protected TYPE abap_bool,
        owner     TYPE string,
        " the attributes of the fields: protect - shown but not ready for
        " input, hide - not shown (the classic variant attributes)
        protect   TYPE string_table,
        hide      TYPE string_table,
      END OF ty_s_variant.
    TYPES ty_t_variant TYPE STANDARD TABLE OF ty_s_variant WITH DEFAULT KEY.

    "! the variants of app the current user sees - the own ones and the
    "! shared ones of the other users, by name
    METHODS load
      IMPORTING
        app           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_variant.

    "! save variant - refused when another user owns it and protected it or
    "! kept it private
    METHODS save
      IMPORTING
        app     TYPE clike
        variant TYPE ty_s_variant
      RAISING
        z2ui5_cx_utk_util_error.

    "! delete the variant name - refused when another user owns it and
    "! protected it; another user's private variant is left alone
    METHODS delete
      IMPORTING
        app  TYPE clike
        name TYPE clike
      RAISING
        z2ui5_cx_utk_util_error.

    "! does the store keep shared and protected variants
    METHODS check_sharing
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the variants of this store among the variants of Z2UI5_UTK1 (HANDLE04)
    CONSTANTS cv_kind TYPE string VALUE `SELSCREEN`.

    TYPES:
      "! the refusals - &1 the variant, &2 its owner
      BEGIN OF ty_s_texts,
        private   TYPE string,
        protected TYPE string,
      END OF ty_s_texts.

    CLASS-METHODS factory
      IMPORTING
        texts         TYPE ty_s_texts OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO z2ui5_cl_utk_var_store.

    "! the payload of a variant as the store writes it into DATA - XML with
    "! the roots TEXT, VALUES, PROTECT and HIDE
    CLASS-METHODS data_of_variant
      IMPORTING
        variant       TYPE z2ui5_cl_utk_var_store=>ty_s_variant
      RETURNING
        VALUE(result) TYPE string.

    "! the variant of a payload of data_of_variant( ) - initial for one that
    "! cannot be read
    CLASS-METHODS variant_of_data
      IMPORTING
        data          TYPE string
      RETURNING
        VALUE(result) TYPE z2ui5_cl_utk_var_store=>ty_s_variant.

  PROTECTED SECTION.
    DATA ms_texts TYPE ty_s_texts.

    CLASS-METHODS user
      RETURNING
        VALUE(result) TYPE string.

    "! the row of variant name of app - initial when there is none
    CLASS-METHODS row_read
      IMPORTING
        app           TYPE clike
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE z2ui5_utk_s_var_head.

    METHODS refusal
      IMPORTING
        text          TYPE string
        name          TYPE clike
        owner         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_utk_var_store IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT result.
    result->ms_texts = texts.
    IF result->ms_texts-private IS INITIAL.
      result->ms_texts-private = `Variant &1 is a private variant of user &2`.
    ENDIF.
    IF result->ms_texts-protected IS INITIAL.
      result->ms_texts-protected = `Variant &1 is protected by user &2`.
    ENDIF.

  ENDMETHOD.

  METHOD user.

    " sy-uname - as abap2UI5 keeps the owner of a draft; on ABAP Cloud the
    " technical name of the user
    result = sy-uname.

  ENDMETHOD.

  METHOD data_of_variant.

    CALL TRANSFORMATION id SOURCE text    = variant-text
                                  values  = variant-values
                                  protect = variant-protect
                                  hide    = variant-hide
                           RESULT XML result.

  ENDMETHOD.

  METHOD variant_of_data.

    TRY.
        CALL TRANSFORMATION id SOURCE XML data
             RESULT text    = result-text
                    values  = result-values
                    protect = result-protect
                    hide    = result-hide.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD row_read.

    DATA lt_head TYPE z2ui5_cl_utk_layo_db=>ty_t_head.
    DATA ls_head LIKE LINE OF lt_head.

    lt_head = z2ui5_cl_utk_layo_db=>select(
        control  = VALUE #( ( sign = `I` option = `EQ` low = z2ui5_cl_utk_layo_db=>cv_control_variant ) )
        handle01 = VALUE #( ( sign = `I` option = `EQ` low = to_upper( app ) ) )
        handle04 = VALUE #( ( sign = `I` option = `EQ` low = cv_kind ) )
        layout   = VALUE #( ( sign = `I` option = `EQ` low = name ) ) ).
    READ TABLE lt_head INTO ls_head INDEX 1.
    IF sy-subrc = 0.
      result = z2ui5_cl_utk_layo_db=>variant_of_head( ls_head ).
    ENDIF.

  ENDMETHOD.

  METHOD refusal.

    result = replace( val  = replace( val  = text
                                      sub  = `&1`
                                      with = name )
                      sub  = `&2`
                      with = owner ).

  ENDMETHOD.

  METHOD check_sharing.

    result = abap_true.

  ENDMETHOD.

  METHOD load.

    DATA ls_variant TYPE z2ui5_cl_utk_var_store=>ty_s_variant.
    DATA lt_head    TYPE z2ui5_cl_utk_layo_db=>ty_t_head.
    DATA ls_head    LIKE LINE OF lt_head.
    DATA lv_user    TYPE string.

    lv_user = user( ).

    lt_head = z2ui5_cl_utk_layo_db=>select(
        control  = VALUE #( ( sign = `I` option = `EQ` low = z2ui5_cl_utk_layo_db=>cv_control_variant ) )
        handle01 = VALUE #( ( sign = `I` option = `EQ` low = to_upper( app ) ) )
        handle04 = VALUE #( ( sign = `I` option = `EQ` low = cv_kind ) ) ).
    SORT lt_head BY layout.

    LOOP AT lt_head INTO ls_head WHERE owner = lv_user OR uname IS INITIAL.
      ls_variant = variant_of_data( ls_head-data ).
      IF ls_variant IS INITIAL AND ls_head-data IS NOT INITIAL.
        CONTINUE.
      ENDIF.
      ls_variant-name      = ls_head-layout.
      ls_variant-owner     = ls_head-owner.
      ls_variant-shared    = boolc( ls_head-uname IS INITIAL ).
      ls_variant-protected = ls_head-protected.
      INSERT ls_variant INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD save.

    DATA ls_head   TYPE z2ui5_cl_utk_layo_db=>ty_s_head.
    DATA lv_shared TYPE abap_bool.
    DATA lv_user   TYPE string.
    DATA ls_old    TYPE z2ui5_utk_s_var_head.

    lv_user = user( ).

    ls_old = row_read( app  = app
                       name = variant-name ).
    IF ls_old IS NOT INITIAL.
      ls_head = z2ui5_cl_utk_layo_db=>head_of_variant( ls_old ).
      CASE z2ui5_cl_utk_layo_db=>check_change( old  = ls_head
                                               user = lv_user ).
        WHEN z2ui5_cl_utk_layo_db=>cs_refusal-private.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = refusal( text  = ms_texts-private
                             name  = variant-name
                             owner = ls_old-owner ).
        WHEN z2ui5_cl_utk_layo_db=>cs_refusal-protected.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = refusal( text  = ms_texts-protected
                             name  = variant-name
                             owner = ls_old-owner ).
      ENDCASE.
    ELSE.
      ls_head-guid     = z2ui5_cl_utk_util_context=>uuid_get_c32( ).
      ls_head-control  = z2ui5_cl_utk_layo_db=>cv_control_variant.
      ls_head-handle01 = to_upper( app ).
      ls_head-handle04 = cv_kind.
      ls_head-layout   = variant-name.
      ls_head-owner    = lv_user.
    ENDIF.

    " sharing and protection belong to the owner - another user keeps them
    " as they are: a shared variant saved over stays in everyone's list
    IF ls_head-owner = lv_user.
      lv_shared         = variant-shared.
      ls_head-protected = variant-protected.
    ELSE.
      lv_shared = boolc( ls_old-uname IS INITIAL ).
    ENDIF.
    IF lv_shared = abap_true.
      CLEAR ls_head-uname.
    ELSE.
      ls_head-uname = ls_head-owner.
    ENDIF.

    ls_head-descr = variant-text.
    GET TIME STAMP FIELD ls_head-changed_at.
    ls_head-data = data_of_variant( variant ).

    z2ui5_cl_utk_layo_db=>save( ls_head ).
    " abap2UI5 rolls back what an app leaves open after its main( )
    COMMIT WORK.

  ENDMETHOD.

  METHOD delete.

    DATA ls_old TYPE z2ui5_utk_s_var_head.

    ls_old = row_read( app  = app
                       name = name ).
    IF ls_old IS INITIAL.
      RETURN.
    ENDIF.

    CASE z2ui5_cl_utk_layo_db=>check_change( old  = z2ui5_cl_utk_layo_db=>head_of_variant( ls_old )
                                             user = user( ) ).
      WHEN z2ui5_cl_utk_layo_db=>cs_refusal-private.
        " another user's private variant is none of this user's business
        RETURN.
      WHEN z2ui5_cl_utk_layo_db=>cs_refusal-protected.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = refusal( text  = ms_texts-protected
                           name  = name
                           owner = ls_old-owner ).
    ENDCASE.

    z2ui5_cl_utk_layo_db=>delete( ls_old-uuid ).
    COMMIT WORK.

  ENDMETHOD.

ENDCLASS.
