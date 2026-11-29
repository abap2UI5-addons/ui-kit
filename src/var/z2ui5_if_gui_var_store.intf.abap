"! The store of the selection variants of an app - a selection screen's
"! values under a name, as the classic variant of a report. The store of
"! ui-kit is z2ui5_cl_gui_var_store (table Z2UI5_T_UK3: shared and
"! protected variants, one owner each); an app plugs in another one (a
"! table of its own, a RAP business object) by implementing this
"! interface. The store travels in the draft of the app - it must be
"! serializable.
INTERFACE z2ui5_if_gui_var_store PUBLIC.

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

ENDINTERFACE.
