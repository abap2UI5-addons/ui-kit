"! Selection variants on the server - kept in table Z2UI5_T_UK3, one
"! namespace per app as in the classic variant maintenance (HANDLE01 the
"! app, HANDLE04 cv_kind). A variant belongs to the user who saved it
"! first; shared it is seen by every user, protected only its owner changes
"! or deletes it, private nobody else touches it. The texts of its refusals
"! are set with factory( texts ). Another store - another table, a RAP
"! business object - inherits from this class and redefines load( ), save( ),
"! delete( ) and check_sharing( ).
CLASS z2ui5_cl_gui_var_store DEFINITION PUBLIC CREATE PUBLIC.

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
        z2ui5_cx_gui_util_error.

    "! delete the variant name - refused when another user owns it and
    "! protected it; another user's private variant is left alone
    METHODS delete
      IMPORTING
        app  TYPE clike
        name TYPE clike
      RAISING
        z2ui5_cx_gui_util_error.

    "! does the store keep shared and protected variants
    METHODS check_sharing
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the variants of this store among the rows of Z2UI5_T_UK3 (HANDLE04)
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
        VALUE(result) TYPE REF TO z2ui5_cl_gui_var_store.

    "! the payload of a variant as the store writes it into DATA - XML with
    "! the roots TEXT, VALUES, PROTECT and HIDE
    CLASS-METHODS data_of_variant
      IMPORTING
        variant       TYPE z2ui5_cl_gui_var_store=>ty_s_variant
      RETURNING
        VALUE(result) TYPE string.

    "! the variant of a payload of data_of_variant( ) - initial for one that
    "! cannot be read
    CLASS-METHODS variant_of_data
      IMPORTING
        data          TYPE string
      RETURNING
        VALUE(result) TYPE z2ui5_cl_gui_var_store=>ty_s_variant.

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
        VALUE(result) TYPE z2ui5_t_uk3.

    METHODS refusal
      IMPORTING
        text          TYPE string
        name          TYPE clike
        owner         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_gui_var_store IMPLEMENTATION.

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

    DATA temp16 TYPE z2ui5_t_uk3-handle01.
    DATA lv_app LIKE temp16.
    DATA temp17 TYPE z2ui5_t_uk3-handle04.
    DATA lv_kind LIKE temp17.
    DATA temp18 TYPE z2ui5_t_uk3-name.
    DATA lv_name LIKE temp18.
    temp16 = to_upper( app ).

    lv_app = temp16.

    temp17 = cv_kind.

    lv_kind = temp17.

    temp18 = name.

    lv_name = temp18.

    SELECT SINGLE * FROM z2ui5_t_uk3 INTO result
      WHERE handle01 = lv_app
        AND handle04 = lv_kind
        AND name     = lv_name
      .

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

    DATA ls_variant TYPE z2ui5_cl_gui_var_store=>ty_s_variant.

    DATA temp19 TYPE z2ui5_t_uk3-handle01.
    DATA lv_app LIKE temp19.
    DATA temp20 TYPE z2ui5_t_uk3-handle04.
    DATA lv_kind LIKE temp20.
    DATA temp21 TYPE z2ui5_t_uk3-owner.
    DATA lv_user LIKE temp21.
    TYPES temp1 TYPE STANDARD TABLE OF z2ui5_t_uk3 WITH DEFAULT KEY.
DATA lt_db TYPE temp1.
    DATA temp23 LIKE LINE OF lt_db.
    DATA lr_db LIKE REF TO temp23.
      DATA temp2 TYPE xsdboolean.
    temp19 = to_upper( app ).

    lv_app = temp19.

    temp20 = cv_kind.

    lv_kind = temp20.

    temp21 = user( ).

    lv_user = temp21.



    SELECT * FROM z2ui5_t_uk3 INTO TABLE lt_db
      WHERE handle01 = lv_app
        AND handle04 = lv_kind
        AND ( owner = lv_user OR uname = space )
      ORDER BY name
      .



    LOOP AT lt_db REFERENCE INTO lr_db.
      ls_variant = variant_of_data( lr_db->data ).
      IF ls_variant IS INITIAL AND lr_db->data IS NOT INITIAL.
        CONTINUE.
      ENDIF.
      ls_variant-name      = lr_db->name.
      ls_variant-owner     = lr_db->owner.

      temp2 = boolc( lr_db->uname IS INITIAL ).
      ls_variant-shared    = temp2.
      ls_variant-protected = lr_db->protected.
      INSERT ls_variant INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD save.

    DATA ls_db TYPE z2ui5_t_uk3.
    DATA lv_shared TYPE abap_bool.

    DATA lv_user TYPE string.
    DATA ls_old TYPE z2ui5_t_uk3.
      DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    lv_user = user( ).

    ls_old = row_read( app  = app
                             name = variant-name ).
    IF ls_old IS NOT INITIAL.
      " another user's private variant is not in this user's list - saved
      " over, it was lost and the new one went to its owner, out of sight
      IF ls_old-uname IS NOT INITIAL AND ls_old-owner <> lv_user.
        RAISE EXCEPTION TYPE z2ui5_cx_gui_util_error
          EXPORTING
            val = refusal( text  = ms_texts-private
                           name  = variant-name
                           owner = ls_old-owner ).
      ENDIF.
      IF ls_old-protected = abap_true AND ls_old-owner <> lv_user.
        RAISE EXCEPTION TYPE z2ui5_cx_gui_util_error
          EXPORTING
            val = refusal( text  = ms_texts-protected
                           name  = variant-name
                           owner = ls_old-owner ).
      ENDIF.
      ls_db = ls_old.
    ELSE.
      ls_db-uuid      = z2ui5_cl_gui_util_context=>uuid_get_c32( ).
      ls_db-handle01  = to_upper( app ).
      ls_db-handle04  = cv_kind.
      ls_db-classname = to_upper( app ).
      ls_db-name      = variant-name.
      ls_db-owner     = lv_user.
    ENDIF.

    " sharing and protection belong to the owner - another user keeps them
    " as they are: a shared variant saved over stays in everyone's list
    IF ls_db-owner = lv_user.
      lv_shared       = variant-shared.
      ls_db-protected = variant-protected.
    ELSE.

      temp3 = boolc( ls_old-uname IS INITIAL ).
      lv_shared = temp3.
    ENDIF.
    IF lv_shared = abap_true.
      CLEAR ls_db-uname.
    ELSE.
      ls_db-uname = ls_db-owner.
    ENDIF.

    temp4 = boolc( lv_shared = abap_false ).
    ls_db-check_usr = temp4.
    ls_db-descr = variant-text.
    GET TIME STAMP FIELD ls_db-changed_at.
    ls_db-data = data_of_variant( variant ).

    MODIFY z2ui5_t_uk3 FROM ls_db.
    " abap2UI5 rolls back what an app leaves open after its main( )
    COMMIT WORK.

  ENDMETHOD.

  METHOD delete.

    DATA ls_old TYPE z2ui5_t_uk3.
    ls_old = row_read( app  = app
                             name = name ).
    " another user's private variant is none of this user's business
    IF ls_old IS INITIAL OR ( ls_old-uname IS NOT INITIAL AND ls_old-owner <> user( ) ).
      RETURN.
    ENDIF.
    IF ls_old-protected = abap_true AND ls_old-owner <> user( ).
      RAISE EXCEPTION TYPE z2ui5_cx_gui_util_error
        EXPORTING
          val = refusal( text  = ms_texts-protected
                         name  = name
                         owner = ls_old-owner ).
    ENDIF.

    DELETE FROM z2ui5_t_uk3 WHERE uuid = ls_old-uuid.
    COMMIT WORK.

  ENDMETHOD.

ENDCLASS.
