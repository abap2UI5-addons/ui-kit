" z2ui5_cl_utk_layo_migrate - the mapping of old rows; no database
CLASS ltcl_heads DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    " the rows of the old head and column tables - the fields by name
    TYPES:
      BEGIN OF ty_s_old_head,
        guid          TYPE c LENGTH 32,
        layout        TYPE c LENGTH 10,
        control       TYPE c LENGTH 15,
        handle01      TYPE c LENGTH 40,
        screen_format TYPE c LENGTH 1,
        descr         TYPE c LENGTH 50,
        def           TYPE c LENGTH 1,
        uname         TYPE c LENGTH 12,
      END OF ty_s_old_head.
    TYPES:
      BEGIN OF ty_s_old_pos,
        guid     TYPE c LENGTH 32,
        pos_guid TYPE c LENGTH 32,
        fname    TYPE c LENGTH 30,
        visible  TYPE abap_bool,
        sequence TYPE int2,
      END OF ty_s_old_pos.

    METHODS heads_with_columns FOR TESTING.

ENDCLASS.


CLASS ltcl_heads IMPLEMENTATION.

  METHOD heads_with_columns.

    DATA lt_old_head TYPE STANDARD TABLE OF ty_s_old_head WITH DEFAULT KEY.
    DATA ls_old_head TYPE ty_s_old_head.
    DATA lt_old_pos  TYPE STANDARD TABLE OF ty_s_old_pos WITH DEFAULT KEY.
    DATA ls_old_pos  TYPE ty_s_old_pos.
    DATA lt_head     TYPE z2ui5_cl_utk_layo_db=>ty_t_head.
    DATA ls_head     LIKE LINE OF lt_head.
    DATA lt_position TYPE z2ui5_cl_utk_layo_db=>ty_t_position.
    DATA ls_position LIKE LINE OF lt_position.

    ls_old_head-guid     = `G1`.
    ls_old_head-layout   = `DEFAULT`.
    ls_old_head-control  = `UI.TABLE`.
    ls_old_head-handle01 = `ZAPP`.
    ls_old_head-def      = abap_true.
    ls_old_head-uname    = `USER1`.
    INSERT ls_old_head INTO TABLE lt_old_head.
    CLEAR ls_old_head.
    ls_old_head-guid     = `G2`.
    ls_old_head-layout   = `SHARED`.
    ls_old_head-handle01 = `ZAPP`.
    INSERT ls_old_head INTO TABLE lt_old_head.

    ls_old_pos-guid     = `G1`.
    ls_old_pos-pos_guid = `P2`.
    ls_old_pos-fname    = `CARRID`.
    ls_old_pos-visible  = abap_true.
    ls_old_pos-sequence = 2.
    INSERT ls_old_pos INTO TABLE lt_old_pos.
    ls_old_pos-pos_guid = `P1`.
    ls_old_pos-fname    = `CONNID`.
    ls_old_pos-sequence = 1.
    INSERT ls_old_pos INTO TABLE lt_old_pos.
    ls_old_pos-guid     = `G2`.
    ls_old_pos-pos_guid = `P3`.
    ls_old_pos-fname    = `FLDATE`.
    INSERT ls_old_pos INTO TABLE lt_old_pos.

    lt_head = z2ui5_cl_utk_layo_migrate=>heads_of_old( old_heads     = lt_old_head
                                                      old_positions = lt_old_pos ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_head ) ).
    READ TABLE lt_head INTO ls_head WITH KEY guid = `G1`.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_equals( exp = `DEFAULT`
                                        act = ls_head-layout ).
    cl_abap_unit_assert=>assert_equals( exp = `ZAPP`
                                        act = ls_head-handle01 ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = ls_head-def ).
    cl_abap_unit_assert=>assert_equals( exp = `USER1`
                                        act = ls_head-owner ).
    " its own columns, in their sequence
    lt_position = z2ui5_cl_utk_layo_db=>positions( ls_head ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_position ) ).
    READ TABLE lt_position INTO ls_position INDEX 1.
    cl_abap_unit_assert=>assert_equals( exp = `CONNID`
                                        act = ls_position-fname ).

    " a shared layout: no user, the one who takes it over owns it
    READ TABLE lt_head INTO ls_head WITH KEY guid = `G2`.
    cl_abap_unit_assert=>assert_subrc( ).
    cl_abap_unit_assert=>assert_initial( ls_head-uname ).
    cl_abap_unit_assert=>assert_equals( exp = sy-uname
                                        act = ls_head-owner ).
    lt_position = z2ui5_cl_utk_layo_db=>positions( ls_head ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( lt_position ) ).

  ENDMETHOD.

ENDCLASS.
