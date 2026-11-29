"! The store of the layouts of a list (an ALV grid) - the classic "Save
"! Layout": per column whether it is hidden, its position, its sort and
"! the rank of the sort, a total and subtotals. The store of ui-kit is
"! z2ui5_cl_gui_layo_store (tables Z2UI5_T_UK1 and _UK2): a layout belongs
"! to the user who saved it first, shared every user sees it, protected
"! only its owner changes or deletes it, and every user has a default
"! layout of his own. An app plugs in another store by implementing this
"! interface. The store travels in the draft of the app - it must be
"! serializable.
INTERFACE z2ui5_if_gui_layo_store PUBLIC.

  INTERFACES if_serializable_object.

  CONSTANTS:
    BEGIN OF cs_sort,
      ascending  TYPE string VALUE `ASC`,
      descending TYPE string VALUE `DESC`,
    END OF cs_sort.

  TYPES:
    "! a column of a layout: position from 1, sort cs_sort and sort_seq its
    "! rank among the sorted columns; text and numeric describe the column
    "! of the list and are not kept
    BEGIN OF ty_s_column,
      name     TYPE string,
      text     TYPE string,
      hidden   TYPE abap_bool,
      position TYPE i,
      sort     TYPE string,
      sort_seq TYPE i,
      sum      TYPE abap_bool,
      subtotal TYPE abap_bool,
      numeric  TYPE abap_bool,
    END OF ty_s_column.
  TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

  TYPES:
    "! a saved layout - is_default: the user's default layout
    BEGIN OF ty_s_saved,
      name       TYPE string,
      is_default TYPE abap_bool,
      layout     TYPE ty_t_column,
      shared     TYPE abap_bool,
      protected  TYPE abap_bool,
      owner      TYPE string,
    END OF ty_s_saved.
  TYPES ty_t_saved TYPE STANDARD TABLE OF ty_s_saved WITH DEFAULT KEY.

  "! the layouts of list handle of app the current user sees - the own
  "! ones first, then the shared ones of the other users
  METHODS load
    IMPORTING
      app           TYPE clike
      handle        TYPE clike
    RETURNING
      VALUE(result) TYPE ty_t_saved.

  "! save layout - refused when another user owns it and protected it or
  "! kept it private. A default layout takes the flag from the other
  "! layouts of the user
  METHODS save
    IMPORTING
      app    TYPE clike
      handle TYPE clike
      layout TYPE ty_s_saved
    RAISING
      z2ui5_cx_gui_util_error.

  "! delete the layout name - refused when another user owns it and
  "! protected it; another user's private layout is left alone
  METHODS delete
    IMPORTING
      app    TYPE clike
      handle TYPE clike
      name   TYPE clike
    RAISING
      z2ui5_cx_gui_util_error.

  "! does the store keep shared and protected layouts
  METHODS check_sharing
    RETURNING
      VALUE(result) TYPE abap_bool.

ENDINTERFACE.
