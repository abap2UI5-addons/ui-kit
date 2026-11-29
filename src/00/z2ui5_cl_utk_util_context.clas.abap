CLASS z2ui5_cl_utk_util_context DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    " abap-toolkit - Utility Functions for ABAP Cloud & Standard ABAP
    " version: `0.0.1`.
    " origin: https://github.com/oblomov-dev/abap-toolkit
    " author: https://github.com/oblomov-dev
    " license: MIT.

    CONSTANTS:
      BEGIN OF cs_ui5_msg_type,
        e TYPE string VALUE `Error` ##NO_TEXT,
        s TYPE string VALUE `Success` ##NO_TEXT,
        w TYPE string VALUE `Warning` ##NO_TEXT,
        i TYPE string VALUE `Information` ##NO_TEXT,
      END OF cs_ui5_msg_type.

    " Environment-abstracted character/format constants. Callers must read
    " these from z2ui5_cl_util instead of referencing cl_abap_char_utilities /
    " cl_abap_format directly, so the dependency on those SAP standard classes
    " lives in exactly one place (this class' class_constructor) and can be
    " ported once for non-ABAP runtimes (e.g. transpiled JS).
    CLASS-DATA cv_char_util_newline        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_cr_lf          TYPE c LENGTH 2 READ-ONLY.
    CLASS-DATA cv_char_util_horizontal_tab TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_charsize       TYPE i          READ-ONLY.
    CLASS-DATA cv_format_e_xml_attr             TYPE i          READ-ONLY.

    " RTTI type-kind / kind / visibility constants, so callers can branch on
    " stored type_kind/kind fields without referencing cl_abap_typedescr /
    " cl_abap_objectdescr directly.
    CLASS-DATA cv_typedescr_typekind_table   TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_dref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_oref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct1 TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct2 TYPE c LENGTH 1 READ-ONLY.

    " the three elementary kinds whose JSON form is not their ABAP form
    " (ISO date/time strings, ISO timestamps) - what a caller converting a
    " scalar between the two representations has to branch on
    CLASS-DATA cv_typedescr_typekind_date    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_time    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_packed  TYPE c LENGTH 1 READ-ONLY.

    " the elementary kinds a caller has to tell apart to write a value into
    " a file and to read it back (the XLSX reader and writer): text, a
    " NUMC with its leading zeros, bytes
    CLASS-DATA cv_typedescr_typekind_char    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_num     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_string  TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_hex     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_xstring TYPE c LENGTH 1 READ-ONLY.

    CLASS-DATA cv_typedescr_kind_struct      TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_elem        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_ref         TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_objectdescr_public         TYPE c LENGTH 1 READ-ONLY.

    CLASS-METHODS class_constructor.

    TYPES:
      BEGIN OF ty_s_name_value,
        n TYPE string,
        v TYPE string,
      END OF ty_s_name_value.
    TYPES ty_t_name_value TYPE STANDARD TABLE OF ty_s_name_value WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_token,
        key      TYPE string,
        text     TYPE string,
        visible  TYPE abap_bool,
        selkz    TYPE abap_bool,
        editable TYPE abap_bool,
      END OF ty_s_token.
    TYPES ty_t_token TYPE STANDARD TABLE OF ty_s_token WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_range,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE string,
        high   TYPE string,
      END OF ty_s_range.
    TYPES ty_t_range TYPE STANDARD TABLE OF ty_s_range WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_filter_multi,
        name            TYPE string,
        t_range         TYPE ty_t_range,
        t_token         TYPE ty_t_token,
        t_token_added   TYPE ty_t_token,
        t_token_removed TYPE ty_t_token,
      END OF ty_s_filter_multi.
    TYPES ty_t_filter_multi TYPE STANDARD TABLE OF ty_s_filter_multi WITH DEFAULT KEY.


    TYPES:
      BEGIN OF ty_s_msg,
        text       TYPE string,
        id         TYPE string,
        no         TYPE string,
        type       TYPE string,
        v1         TYPE string,
        v2         TYPE string,
        v3         TYPE string,
        v4         TYPE string,
        timestampl TYPE timestampl,
        t_meta     TYPE ty_t_name_value,
      END OF ty_s_msg,
      ty_t_msg TYPE STANDARD TABLE OF ty_s_msg WITH DEFAULT KEY.


    CLASS-METHODS ui5_get_msg_type
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.


    CLASS-METHODS msg_get_t
      IMPORTING
        !val          TYPE any
        !val2         TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS rtti_get_data_element_text_l
      IMPORTING
        !val          TYPE any
      RETURNING
        VALUE(result) TYPE string.

    " Extracts the DDIC data element name (`\TYPE=...` part of the absolute
    " name) from a component's elementary type, so callers do not reference
    " cl_abap_elemdescr directly.
    CLASS-METHODS rtti_get_ddic_type_name
      IMPORTING
        type          TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE string.


    TYPES:
      BEGIN OF ty_s_sel_tab_type,
        tabledescr       TYPE REF TO cl_abap_tabledescr,
        check_table_line TYPE abap_bool,
      END OF ty_s_sel_tab_type.

    " Builds a working table type from the line type of the source table. If
    " the source line is elementary it is wrapped into a `TAB_LINE` component
    " (check_table_line reports whether that happened). By default no extra
    " column is added; when add_sel_field = abap_true an additional boolean
    " flag column named sel_field_name (default `ZZSELKZ`) is inserted.
    " Keeps the dynamic RTTI type construction (describe_by_data / create) in
    " one place so it can be ported once for non-ABAP runtimes.
    " `ir_tab` keeps its Hungarian name against the `val` convention used by
    " the rest of this class: abap2UI5's frozen src/99 package passes it as a
    " NAMED argument and cannot be edited, so renaming it there is blocked -
    " and a rename only in this catalog would show up as drift on every sync.
    " Rename it once that consumer drops the call.
    CLASS-METHODS rtti_create_sel_tab_type
      IMPORTING
        ir_tab         TYPE REF TO data
        add_sel_field  TYPE abap_bool DEFAULT abap_false
        sel_field_name TYPE clike     DEFAULT `ZZSELKZ`
      RETURNING
        VALUE(result)  TYPE ty_s_sel_tab_type.

    CLASS-METHODS msg_get
      IMPORTING
        VALUE(val)    TYPE any
        VALUE(val2)   TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    CLASS-METHODS msg_get_by_msg
      IMPORTING
        id            TYPE any
        no            TYPE any
        v1            TYPE any OPTIONAL
        v2            TYPE any OPTIONAL
        v3            TYPE any OPTIONAL
        v4            TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    " depth guards the mutual recursion between these two (an include whose
    " expansion reaches itself would otherwise be an unbounded stack).
    " Optional and last in the list, so every existing caller is unaffected
    CLASS-METHODS rtti_get_t_attri_by_include
      IMPORTING
        !type         TYPE REF TO cl_abap_datadescr
        depth         TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    CLASS-METHODS expand_components
      IMPORTING
        val           TYPE abap_component_tab
        depth         TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    TYPES:
      BEGIN OF ty_s_fix_val,
        low   TYPE string,
        high  TYPE string,
        descr TYPE string,
      END OF ty_s_fix_val.
    TYPES ty_t_fix_val TYPE STANDARD TABLE OF ty_s_fix_val WITH DEFAULT KEY.

    CLASS-METHODS rtti_get_t_ddic_fixed_values
      IMPORTING
        rollname      TYPE clike
        langu         TYPE clike DEFAULT sy-langu
      RETURNING
        VALUE(result) TYPE ty_t_fix_val ##NEEDED.

    CLASS-METHODS itab_get_itab_by_csv
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS itab_get_csv_by_itab
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS filter_itab
      IMPORTING
        filter TYPE ty_t_filter_multi
      CHANGING
        val     TYPE STANDARD TABLE.

    CLASS-METHODS filter_get_multi_by_data
      IMPORTING
        val           TYPE data
      RETURNING
        VALUE(result) TYPE ty_t_filter_multi.

    CLASS-METHODS filter_get_sql_where
      IMPORTING
        val           TYPE ty_t_filter_multi
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS url_param_get
      IMPORTING
        val           TYPE clike
        url           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_get_classname_by_ref
      IMPORTING
        val           TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS json_stringify
      IMPORTING
        !any          TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS xml_parse
      IMPORTING
        !xml TYPE clike
      EXPORTING
        !any TYPE any.

    CLASS-METHODS xml_stringify
      IMPORTING
        !any          TYPE any
      RETURNING
        VALUE(result) TYPE string
      RAISING
        cx_xslt_serialization_error.

    CLASS-METHODS boolean_check_by_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS boolean_abap_2_json
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS json_parse
      IMPORTING
        val   TYPE any
      CHANGING
        !data TYPE any.

    CLASS-METHODS c_trim_upper
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS xml_srtti_stringify
      IMPORTING
        !data         TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS xml_srtti_parse
      IMPORTING
        rtti_data     TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS time_get_timestampl
      RETURNING
        VALUE(result) TYPE timestampl.

    "! The current time stamp in whole seconds, as GET TIME STAMP fills a
    "! TIMESTAMP: truncated. time_get_timestampl assigned to a TIMESTAMP
    "! field rounds instead, and can land a second in the future.
    CLASS-METHODS time_get_timestamp
      RETURNING
        VALUE(result) TYPE timestamp.

    CLASS-METHODS c_trim
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS c_trim_lower
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS url_param_get_tab
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS rtti_get_t_attri_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_attrdescr_tab.

    CLASS-METHODS rtti_get_t_attri_by_any
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE cl_abap_structdescr=>component_table.

    CLASS-METHODS rtti_get_t_attri_by_table_name
      IMPORTING
        table_name    TYPE any
      RETURNING
        VALUE(result) TYPE cl_abap_structdescr=>component_table.

    CLASS-METHODS rtti_get_type_name
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_check_class_exists
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS rtti_create_tab_by_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! A standard table whose line is built from components - the
    "! structdescr, the tabledescr and the CREATE DATA in one call.
    "! cx_sy_struct_creation and cx_sy_table_creation reach the caller.
    "! @parameter val    | the components, e.g. from rtti_get_t_attri_by_table_name
    "! @parameter result | a reference to the new, empty table
    CLASS-METHODS rtti_create_tab_by_comps
      IMPORTING
        val           TYPE abap_component_tab
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! A standard table whose line has one string component per name - the
    "! table for a file whose columns are only known when it is read (CSV,
    "! XLSX). The names have to be valid and unique component names.
    "! @parameter val    | the component names, in the order of the columns
    "! @parameter result | a reference to the new, empty table
    CLASS-METHODS rtti_create_tab_by_names
      IMPORTING
        val           TYPE string_table
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS rtti_get_type_kind
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_check_ref_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS boolean_check_by_name
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS filter_get_token_t_by_range_t
      IMPORTING
        val           TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_token ##NEEDED.

    CLASS-METHODS filter_get_token_range_mapping
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS itab_corresponding
      IMPORTING
        val  TYPE STANDARD TABLE
      CHANGING
        !tab TYPE STANDARD TABLE.

    CLASS-METHODS itab_filter_by_val
      IMPORTING
        val         TYPE clike
        fields      TYPE string_table OPTIONAL
        ignore_case TYPE abap_bool DEFAULT abap_false
      CHANGING
        !tab        TYPE STANDARD TABLE.

    CLASS-METHODS itab_get_by_struc
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS itab_filter_by_t_range
      IMPORTING
        val  TYPE ty_t_filter_multi
      CHANGING
        !tab TYPE STANDARD TABLE.

    CLASS-METHODS conv_copy_ref_data
      IMPORTING
        !from         TYPE any
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! The content of a data URI (data:[mime][;base64],payload) - see
    "! conv_get_file_by_data_uri. A bare base64 payload without the
    "! `data:...,` prefix is decoded as base64.
    CLASS-METHODS conv_get_xstring_by_data_uri
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    TYPES:
      BEGIN OF ty_s_data_uri,
        mime_type TYPE string,
        content   TYPE xstring,
      END OF ty_s_data_uri.

    "! A data URI (RFC 2397, data:[mime][;charset=...][;base64],payload) as
    "! MIME type and content: the payload base64-decoded when the header
    "! says `;base64`, otherwise percent-decoded to its bytes (text between
    "! the escapes as UTF-8). The MIME type is lower case; when the URI
    "! names none, or only application/octet-stream, it is taken from
    "! file_name (file_get_mimetype) if one is given. A bare base64 payload
    "! without the `data:...,` prefix is decoded as base64.
    CLASS-METHODS conv_get_file_by_data_uri
      IMPORTING
        val           TYPE clike
        file_name     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_data_uri.

    "! Run a conversion exit: CONVERSION_EXIT_&lt;convexit&gt;_INPUT, or _OUTPUT.
    "!
    "!   conv_exit( EXPORTING convexit = `MATN1` CHANGING value = lv_matnr ).
    "!   conv_exit( EXPORTING convexit = `ALPHA` from = i_vbeln CHANGING value = lv_docno ).
    "!
    "! A value the exit refuses - a unit that does not exist, a material
    "! number too long - raises z2ui5_cx_utk_util_error with the exit's own
    "! message; VALUE is then left as it was. A caller that can live with
    "! the unconverted value catches it and carries on.
    "!
    "! @parameter convexit | the exit's name: ALPHA, MATN1, CUNIT, HUID, ...
    "! @parameter output   | abap_true: the _OUTPUT direction
    "! @parameter from     | the value to convert, when it is not VALUE itself. The
    "!                       target's type decides the result - ALPHA pads to its length
    "! @parameter value    | converted in place, or the target of FROM
    "! @raising z2ui5_cx_utk_util_error | the exit refused the value, or does not exist
    CLASS-METHODS conv_exit
      IMPORTING
        convexit TYPE clike
        output   TYPE abap_bool DEFAULT abap_false
        from     TYPE any       OPTIONAL
      CHANGING
        value    TYPE data
      RAISING
        z2ui5_cx_utk_util_error.

    CLASS-METHODS rtti_check_clike
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS c_ends_with
      IMPORTING
        val           TYPE clike
        suffix        TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS rtti_check_table
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS rtti_check_structure
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! whether a type kind is a number: i, int1, int2, int8, p, f,
    "! decfloat16, decfloat34 - the one list the number checks share. int8
    "! by its value `8`, a constant lower releases do not have. Public for
    "! a caller that holds the type kind of a component, not its value
    CLASS-METHODS rtti_check_typekind_number
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS conv_string_to_number
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE decfloat34.

    " ========== Barcodes (GS1) ==========


    " ========== Barcodes (own formats) ==========



    " ========== Parallel Processing ==========


    " ========== Long Texts (SAPscript) ==========


    " ========== Report Variants ==========


    " ========== Attachments (Generic Object Services) ==========



    " ========== Lock Extensions ==========

    " ========== Number Range ==========

    " ========== Change Documents ==========

    " ========== Background Job ==========

    " ========== Email ==========


    TYPES:
      BEGIN OF ty_s_data_element_text,
        header TYPE string,
        short  TYPE string,
        medium TYPE string,
        long   TYPE string,
      END OF ty_s_data_element_text.

    TYPES:
      BEGIN OF ty_s_class_descr,
        classname   TYPE string,
        description TYPE string,
      END OF ty_s_class_descr.
    TYPES ty_t_classes TYPE STANDARD TABLE OF ty_s_class_descr WITH DEFAULT KEY.


    CLASS-METHODS check_abap_cloud
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the system fields sy_get hands out, in the types SYST gives them
    TYPES:
      BEGIN OF ty_s_sy,
        datum TYPE d,
        uzeit TYPE t,
        uname TYPE c LENGTH 12,
        sysid TYPE c LENGTH 8,
        saprl TYPE c LENGTH 4,
      END OF ty_s_sy.

    " THE one place that reads a system field for its VALUE - date, time,
    " user, system id, release. Every other class asks here
    " (sy_get( )-uname), for two reasons: ABAP for Cloud Development reports
    " the old system fields on every statement that names one ("The old
    " variant of SY-DATUM should not be used ..."), so one reader is one
    " finding per field instead of one per use; and the day one of them
    " has to come from another API, it changes here and nowhere else.
    " Not meant: sy-subrc, sy-tabix and sy-index - those are the result of
    " the statement before them and have to be read where it stands
    CLASS-METHODS sy_get
      RETURNING
        VALUE(result) TYPE ty_s_sy.

    CLASS-METHODS uuid_get_c32
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS rtti_get_data_element_texts
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_data_element_text.

    CLASS-METHODS conv_decode_x_base64
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS conv_encode_x_base64
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS conv_get_string_by_xstring
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS conv_get_xstring_by_string
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    " read_description defaults to off: filling it costs one repository
    " read PER implementing class (SEO_CLASS_READ / XCO), and the common
    " caller - interface implementer discovery - only ever reads the
    " classname. Optional and last in the list, so it is additive
    CLASS-METHODS rtti_get_classes_impl_intf
      IMPORTING
        val              TYPE clike
        read_description TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE ty_t_classes.

    " abap_true for values that can be rendered into a text without a
    " conversion dump - the elementary types. Anything structured (struct,
    " table, reference) must be excluded before a generic `|{ val }|`.
    CLASS-METHODS rtti_check_printable
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " The source-code position an exception was raised at, as
    " `<program> / <include> / line <n>`; empty when the runtime supplies
    " none. Wraps cx_root->get_source_position so the dependency on the SAP
    " standard exception API stays inside this class. This is what identifies
    " the failing method for exceptions that carry no text of their own -
    " a CX_SY_MOVE_CAST_ERROR only says which types did not match, the
    " position says where.
    CLASS-METHODS error_get_source_position
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE string.

    " Every public, non-static, non-constant attribute of an exception that
    " has a printable value - the class-specific payload the text alone does
    " not carry (source/target type of a cast error, the offending value of a
    " conversion error, DB object of an SQL error, ...). The general cx_root
    " attributes (PREVIOUS, TEXTID, IS_RESUMABLE, KERNEL_ERRID) are skipped -
    " the caller renders them itself or they carry no information.
    CLASS-METHODS error_get_attributes
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS rtti_get_t_fixvalues
      IMPORTING
        elemdescr     TYPE REF TO cl_abap_elemdescr
        langu         TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_fix_val.

    CLASS-METHODS rtti_get_table_desrc
      IMPORTING
        tabname       TYPE clike
        langu         TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string ##NEEDED.

    CLASS-METHODS msg_map
      IMPORTING
        name          TYPE clike
        val           TYPE data
        msg           TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    TYPES: BEGIN OF ty_usr01,
             mandt         TYPE c LENGTH 3,     " Client
             bname         TYPE c LENGTH 12,    " User Name
             stcod         TYPE c LENGTH 20,    " Start Menu (old)
             spld          TYPE c LENGTH 4,     " Output Device
             splg          TYPE c LENGTH 1,     " Print Parameter 1
             spdb          TYPE c LENGTH 1,     " Print Parameter 2
             spda          TYPE c LENGTH 1,     " Print Parameter 3
             datfm         TYPE c LENGTH 1,     " Date Format
             dcpfm         TYPE c LENGTH 1,     " Decimal Format
             hdest         TYPE c LENGTH 8,     " Host Destination
             hmand         TYPE c LENGTH 3,     " Default Host Client
             hname         TYPE c LENGTH 12,    " Default Host Username
             menon         TYPE c LENGTH 1,     " Automatic Start
             menue         TYPE c LENGTH 20,    " Menu Name
             strtt         TYPE c LENGTH 20,    " Start Menu (again)
             langu         TYPE c LENGTH 1,     " Logon Language
             cattkennz     TYPE c LENGTH 1,     " CATT Test Status
             timefm        TYPE c LENGTH 1,     " Time Format (12h/24h)
             ianatzonecode TYPE n LENGTH 4,     " IANA Timezone Code
           END OF ty_usr01.

    TYPES:
      BEGIN OF ty_s_dfies,
        tabname     TYPE c LENGTH 30,
        fieldname   TYPE c LENGTH 30,
        langu       TYPE string,
        position    TYPE n LENGTH 4,
        offset      TYPE n LENGTH 6,
        domname     TYPE c LENGTH 30,
        rollname    TYPE c LENGTH 30,
        checktable  TYPE c LENGTH 30,
        leng        TYPE n LENGTH 6,
        intlen      TYPE n LENGTH 6,
        outputlen   TYPE n LENGTH 6,
        decimals    TYPE n LENGTH 6,
        datatype    TYPE c LENGTH 4,
        inttype     TYPE c LENGTH 1,
        reftable    TYPE c LENGTH 30,
        reffield    TYPE c LENGTH 30,
        precfield   TYPE c LENGTH 30,
        authorid    TYPE c LENGTH 3,
        memoryid    TYPE c LENGTH 20,
        logflag     TYPE c LENGTH 1,
        mask        TYPE c LENGTH 20,
        masklen     TYPE n LENGTH 4,
        convexit    TYPE c LENGTH 5,
        headlen     TYPE n LENGTH 2,
        scrlen1     TYPE n LENGTH 2,
        scrlen2     TYPE n LENGTH 2,
        scrlen3     TYPE n LENGTH 2,
        fieldtext   TYPE c LENGTH 60,
        reptext     TYPE c LENGTH 55,
        scrtext_s   TYPE c LENGTH 10,
        scrtext_m   TYPE c LENGTH 20,
        scrtext_l   TYPE c LENGTH 40,
        keyflag     TYPE c LENGTH 1,
        lowercase   TYPE c LENGTH 1,
        mac         TYPE c LENGTH 1,
        genkey      TYPE c LENGTH 1,
        noforkey    TYPE c LENGTH 1,
        valexi      TYPE c LENGTH 1,
        noauthch    TYPE c LENGTH 1,
        sign        TYPE c LENGTH 1,
        dynpfld     TYPE c LENGTH 1,
        f4availabl  TYPE c LENGTH 1,
        comptype    TYPE c LENGTH 1,
        lfieldname  TYPE c LENGTH 132,
        ltrflddis   TYPE c LENGTH 1,
        bidictrlc   TYPE c LENGTH 1,
        outputstyle TYPE n LENGTH 2,
        nohistory   TYPE c LENGTH 1,
        ampmformat  TYPE c LENGTH 1,
      END OF ty_s_dfies,
      ty_t_dfies TYPE STANDARD TABLE OF ty_s_dfies WITH DEFAULT KEY.

    CLASS-METHODS rtti_get_t_dfies_by_table_name
      IMPORTING
        table_name    TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_dfies.

    CLASS-METHODS tab_get_where_by_dfies
      IMPORTING
        mv_check_tab_field TYPE string
        ms_data_row        TYPE REF TO data
        it_dfies           TYPE ty_t_dfies
      RETURNING
        VALUE(result)      TYPE string.

    TYPES trobj_name     TYPE c LENGTH 120.
    TYPES sxco_transport TYPE c LENGTH 20.
    TYPES:
      BEGIN OF ty_s_transport,
        short_description TYPE string,
        transport         TYPE sxco_transport,
        task              TYPE sxco_transport,
        selkz             TYPE abap_bool,
        locl              TYPE abap_bool,
      END OF ty_s_transport.

    TYPES ty_t_data TYPE STANDARD TABLE OF ty_s_transport WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_dfies_2,
        tabname     TYPE c LENGTH 30,  " Table Name
        fieldname   TYPE c LENGTH 30,  " Field Name
        langu       TYPE c LENGTH 1,   " Language Key
        position    TYPE n LENGTH 4,   " Position of the field in the table
        offset      TYPE n LENGTH 6,   " Offset of a field
        domname     TYPE c LENGTH 30,  " Domain name
        rollname    TYPE c LENGTH 30,  " Data element (semantic domain)
        checktable  TYPE c LENGTH 30,  " Check Table
        leng        TYPE n LENGTH 6,   " Length (Characters)
        intlen      TYPE n LENGTH 6,   " Internal Length (Bytes)
        outputlen   TYPE n LENGTH 6,   " Output Length
        decimals    TYPE n LENGTH 6,   " Number of Decimal Places
        datatype    TYPE c LENGTH 4,   " Dynpro Data Type
        inttype     TYPE c LENGTH 1,   " ABAP Data Type (C,D,N,...)
        reftable    TYPE c LENGTH 30,  " Reference Table
        reffield    TYPE c LENGTH 30,  " Reference Field
        precfield   TYPE c LENGTH 30,  " Included Table Name
        authorid    TYPE c LENGTH 3,   " Authorization Class
        memoryid    TYPE c LENGTH 20,  " Set/Get Parameter ID
        logflag     TYPE c LENGTH 1,   " Change Documents Indicator
        mask        TYPE c LENGTH 20,  " Template
        masklen     TYPE n LENGTH 4,   " Template Length
        convexit    TYPE c LENGTH 5,   " Conversion Routine
        headlen     TYPE n LENGTH 2,   " Heading Length
        scrlen1     TYPE n LENGTH 2,   " Short Field Label Length
        scrlen2     TYPE n LENGTH 2,   " Medium Field Label Length
        scrlen3     TYPE n LENGTH 2,   " Long Field Label Length
        fieldtext   TYPE c LENGTH 60,  " Short Description
        reptext     TYPE c LENGTH 55,  " Heading
        scrtext_s   TYPE c LENGTH 10,  " Short Field Label
        scrtext_m   TYPE c LENGTH 20,  " Medium Field Label
        scrtext_l   TYPE c LENGTH 40,  " Long Field Label
        keyflag     TYPE c LENGTH 1,   " Key Field Indicator
        lowercase   TYPE c LENGTH 1,   " Lowercase Allowed
        mac         TYPE c LENGTH 1,   " Search Help Attached
        genkey      TYPE c LENGTH 1,   " Flag (X or Blank)
        noforkey    TYPE c LENGTH 1,   " Flag (X or Blank)
        valexi      TYPE c LENGTH 1,   " Fixed Values Exist
        noauthch    TYPE c LENGTH 1,   " Flag (X or Blank)
        sign        TYPE c LENGTH 1,   " Sign Flag
        dynpfld     TYPE c LENGTH 1,   " Field Displayed on Dynpro
        f4availabl  TYPE c LENGTH 1,   " Input Help Available
        comptype    TYPE c LENGTH 1,   " Component Type
        lfieldname  TYPE c LENGTH 132, " Long Field Name
        ltrflddis   TYPE c LENGTH 1,   " Left-to-Right Write Direction
        bidictrlc   TYPE c LENGTH 1,   " No BIDI Character Filtering
        outputstyle TYPE n LENGTH 2,   " Output Style (Decfloat Types)
        nohistory   TYPE c LENGTH 1,   " Input History Deactivated
        ampmformat  TYPE c LENGTH 1,   " AM/PM Time Format Indicator
      END OF ty_s_dfies_2.
    TYPES ty_t_dfies_2 TYPE STANDARD TABLE OF ty_s_dfies_2 WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_shlp_intdescr,
        issimple         TYPE c LENGTH 1,   " Elementary Search Help Flag
        hotkey           TYPE c LENGTH 1,   " Hot Key
        selmtype         TYPE c LENGTH 1,   " Category of Selection Method
        selmethod        TYPE c LENGTH 30,  " Selection Method Name
        texttab          TYPE c LENGTH 30,  " Text Table Name
        selmexit         TYPE c LENGTH 30,  " Search Help Exit
        dialogtype       TYPE c LENGTH 1,   " Dialog Type
        ddlanguage       TYPE c LENGTH 1,   " Language Key
        ddtext           TYPE c LENGTH 60,  " Short Text
        dialoginfo       TYPE c LENGTH 1,   " Flag: SELFIELDS/LISTFIELDS read
        f4state          TYPE c LENGTH 1,   " Internal Usage Only
        tabname          TYPE c LENGTH 30,  " Table Name
        fieldname        TYPE c LENGTH 30,  " Field Name
        title            TYPE c LENGTH 60,  " Title Text
        history          TYPE c LENGTH 1,   " Deprecated Usage
        handle           TYPE int4,         " Reference Handle (int4)
        autosuggest      TYPE c LENGTH 1,   " Autosuggest Flag
        fuzzy_search     TYPE c LENGTH 1,   " Fuzzy Search Flag
        fuzzy_similarity TYPE p DECIMALS 1 LENGTH 2, " Accuracy for Fuzzy Search (DEC 2,1)
      END OF ty_shlp_intdescr.

    TYPES:
      BEGIN OF ty_ddshiface,
        shlpfield  TYPE c LENGTH 30,  " Field Name for Pass by Value to F4 Help
        valtabname TYPE c LENGTH 30,  " Structure Name for Input Help Assignment
        valfield   TYPE c LENGTH 132, " Field for Input Help Assignment
        value      TYPE c LENGTH 132, " Field Content from Dynpro
        internal   TYPE c LENGTH 1,   " Flag: Internal Representation
        dispfield  TYPE c LENGTH 1,   " Display-Only Field Flag
        f4field    TYPE c LENGTH 1,   " F4 Pressed Flag
        topshlpnam TYPE c LENGTH 30,  " Higher-Level Search Help Name
        topshlpfld TYPE c LENGTH 30,  " Field of Higher-Level Search Help
      END OF ty_ddshiface.

    TYPES:
      BEGIN OF ty_ddshfprop,
        fieldname  TYPE c LENGTH 30, " Name of Search Help Parameter
        shlpinput  TYPE c LENGTH 1,  " IMPORT Parameter Flag
        shlpoutput TYPE c LENGTH 1,  " EXPORT Parameter Flag
        shlpselpos TYPE n LENGTH 2,  " Position in Dialog Box
        shlplispos TYPE n LENGTH 2,  " Position in Hit List
        shlpseldis TYPE c LENGTH 1,  " Display Field in Dialog Box
        defaultval TYPE c LENGTH 21, " Default Value
      END OF ty_ddshfprop.

    TYPES:
      BEGIN OF ty_ddshselopt,
        shlpname  TYPE c LENGTH 30, " Name of Search Help
        shlpfield TYPE c LENGTH 30, " Name of Search Help Parameter
        sign      TYPE c LENGTH 1,  " Include/Exclude Flag (I/E)
        option    TYPE c LENGTH 2,  " Selection Option (EQ/BT/CP/..)
        low       TYPE c LENGTH 45, " Low Value for Selection
        high      TYPE c LENGTH 45, " High Value for Selection
      END OF ty_ddshselopt.

    TYPES:
      BEGIN OF ty_ddshtextsearch_field,
        fieldname TYPE c LENGTH 30, " Name of a searchable field (freely chosen, not specified by SAP)
      END OF ty_ddshtextsearch_field.

    TYPES tt_ddshtextsearch_fields TYPE STANDARD TABLE OF ty_ddshtextsearch_field WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_ddshtextsearch,
        request TYPE c LENGTH 60,              " Text Search Request
        fields  TYPE tt_ddshtextsearch_fields, " Fields eligible for text search
      END OF ty_ddshtextsearch.

    TYPES:
      BEGIN OF ty_shlp_descr,
        shlpname   TYPE c LENGTH 30,       " Name of a Search Help
        shlptype   TYPE c LENGTH 2,        " Type of an input help (fixed values)
        intdescr   TYPE ty_shlp_intdescr,  " Placeholder for Internal Info of Search Help
        interface  TYPE STANDARD TABLE OF ty_ddshiface WITH DEFAULT KEY,                      " Placeholder for Interface of Search Help
        fielddescr TYPE STANDARD TABLE OF ty_s_dfies_2 WITH DEFAULT KEY,
        fieldprop  TYPE STANDARD TABLE OF ty_ddshfprop WITH DEFAULT KEY,
        selopt     TYPE STANDARD TABLE OF ty_ddshselopt WITH DEFAULT KEY,
        textsearch TYPE ty_ddshtextsearch,
      END OF ty_shlp_descr.

    CLASS-METHODS bus_tr_read
      RETURNING
        VALUE(mt_data) TYPE ty_t_data.

    CLASS-METHODS bus_tr_add
      IMPORTING
        ir_data      TYPE REF TO data
        iv_tabname   TYPE string
        is_transport TYPE ty_s_transport
        iv_commit    TYPE abap_bool DEFAULT abap_true.

    "! iv_max_rows - at most this many rows (F4IF_SELECT_VALUES-MAXRECORDS);
    "! 0 reads all of them, as before the parameter existed
    CLASS-METHODS bus_search_help_read
      IMPORTING
        iv_max_rows    TYPE i DEFAULT 0
      CHANGING
        ms_shlp        TYPE ty_shlp_descr
        mv_fname       TYPE string
        mv_table       TYPE string
        mr_data        TYPE REF TO data
        mt_result_desc TYPE ty_t_dfies_2
        mv_shlpfield   TYPE string
        mt_data        TYPE REF TO data
        ms_data_row    TYPE REF TO data.

    " ========== Business Application Log (BAL) ==========


    " ========== Transport Requests ==========



    " ========== Enqueue/Dequeue Locks ==========



    " ========== System Services ==========



    " ========== XLSX / ZIP ==========

    TYPES:
      BEGIN OF ty_s_zip_file,
        name    TYPE string,
        content TYPE xstring,
      END OF ty_s_zip_file.
    TYPES ty_t_zip_file TYPE STANDARD TABLE OF ty_s_zip_file WITH DEFAULT KEY.

    CLASS-METHODS zip_pack
      IMPORTING
        !files        TYPE ty_t_zip_file
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS zip_unpack
      IMPORTING
        !val          TYPE xstring
      RETURNING
        VALUE(result) TYPE ty_t_zip_file.

    "! A ZIP archive opened, its files unpacked one at a time with
    "! zip_get( ) - for an archive of which a few files are read. Raises,
    "! like zip_unpack( ), for data that is no ZIP archive.
    CLASS-METHODS zip_load
      IMPORTING
        !val          TYPE xstring
      RETURNING
        VALUE(result) TYPE REF TO object.

    "! the names of the files of an archive opened with zip_load( )
    CLASS-METHODS zip_names
      IMPORTING
        !zip          TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string_table.

    "! one file of an archive opened with zip_load( ), unpacked - raises
    "! for a name the archive does not have, or a file that cannot be unpacked
    CLASS-METHODS zip_get
      IMPORTING
        !zip          TYPE REF TO object
        !name         TYPE clike
      RETURNING
        VALUE(result) TYPE xstring.

    " ========== XML pull reader ==========

    TYPES:
      BEGIN OF ty_s_xml_attribute,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_xml_attribute.
    TYPES ty_t_xml_attribute TYPE STANDARD TABLE OF ty_s_xml_attribute WITH DEFAULT KEY.

    CONSTANTS:
      "! the kinds of node xml_reader_next( ) hands out - `end` (initial) when
      "! the document is read to its end
      BEGIN OF cs_xml_node,
        open  TYPE string VALUE `O` ##NO_TEXT,
        close TYPE string VALUE `C` ##NO_TEXT,
        value TYPE string VALUE `V` ##NO_TEXT,
        end   TYPE string VALUE `` ##NO_TEXT,
      END OF cs_xml_node.

    "! A reader over an XML document, node by node and without building a
    "! tree - what a large document (the sheet of a workbook) needs. The
    "! handle goes to xml_reader_next( ); it is the sXML reader, which is
    "! there on every release down to 7.02 and released on ABAP Cloud, and
    "! this class is the only one that names it. A text of blanks only
    "! arrives where it is all an element holds; the indentation between
    "! two elements is not reported
    CLASS-METHODS xml_reader_create
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE REF TO object.

    "! The next node of the document: an element opening (name, and its
    "! attributes when t_attribute is asked for), its text (value) or its
    "! end (name). Names come without their namespace prefix. kind is
    "! initial (cs_xml_node-end) behind the last node
    CLASS-METHODS xml_reader_next
      IMPORTING
        reader      TYPE REF TO object
      EXPORTING
        kind        TYPE string
        name        TYPE string
        value       TYPE string
        t_attribute TYPE ty_t_xml_attribute.

    TYPES ty_t_codepoint TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    "! The Unicode code points of a text, one row per character. A
    "! character outside the Basic Multilingual Plane, which a string
    "! holds as two UTF-16 code units, is one row
    CLASS-METHODS c_get_codepoints
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_codepoint.



    "! Escape a text for an XML attribute value: `&`, `<`, `>`, `"` as
    "! entities, LF, CR and TAB as character references (attribute-value
    "! normalization would turn them into blanks), and the control
    "! characters XML 1.0 forbids outright dropped. Degrades when the
    "! codepage API is missing - see the method.
    CLASS-METHODS c_escape_xml
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS file_get_mimetype
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! tz: an SAP time zone key (TTZZ, at most six characters: `UTC`,
    "! `CET`, `EST`) - not an IANA name like Europe/Berlin. A zone that is
    "! no key, or a conversion that fails, raises z2ui5_cx_utk_util_error;
    "! it returned an empty or wrong date and time.
    CLASS-METHODS time_stampl_to_tz
      IMPORTING
        val  TYPE timestampl
        tz   TYPE clike DEFAULT `UTC`
      EXPORTING
        date TYPE d
        time TYPE t.

    "! Reset the table buffer of a database table on the application server,
    "! so a buffered customizing table shows a change at once and not only
    "! after the buffer synchronisation. Nothing happens on ABAP Cloud, which
    "! has no SBUF_GENERIC_RESET, nor for an unbuffered table.
    "! @parameter val | the database table
    CLASS-METHODS db_reset_table_buffer
      IMPORTING
        val TYPE clike.


    "! A digest of a text for EQUALITY comparisons only - a fixed 64
    "! characters standing in for a text nobody has to read back (the
    "! client-model snapshot a draft carries, z2ui5_cl_ui5_app_cont). SHA-256
    "! over the characters through cl_abap_message_digest (7.02 and up,
    "! released in ABAP Cloud, open-abap-core has it too; named dynamically);
    "! where the class is absent or cannot answer, the text itself is the
    "! answer, so a comparison still holds. The same input always gives the
    "! same answer within one system; it is never stored for longer than a
    "! draft lives
    CLASS-METHODS hash_string
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The way back for xml_srtti_stringify_pair: one parse per document
    CLASS-METHODS xml_srtti_parse_pair
      IMPORTING
        iv_type       TYPE clike
        iv_data       TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! The decimals of a currency: TCURX on premise, I_Currency on ABAP
    "! Cloud - 2 for one the system does not list (SAP's rule: a currency
    "! without an entry has two), and for one that cannot be read.
    CLASS-METHODS currency_get_decimals
      IMPORTING
        currency      TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! The decimals a unit of measure is shown with: T006-DECAN on premise,
    "! I_UnitOfMeasure on ABAP Cloud - -1 for a unit the system does not
    "! list, or that cannot be read.
    CLASS-METHODS unit_get_decimals
      IMPORTING
        unit          TYPE clike
      RETURNING
        VALUE(result) TYPE i.


    "! The name in upper case when it is a single name of a DDIC structure
    "! type - a database table or view - and empty for anything else: a
    "! dynamic FROM built from it holds no join, alias or further clause.
    "! Never raises.
    CLASS-METHODS db_get_table_name
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.
    TYPES:
      "! the DDIC reference field of an amount (CURR, referencing a CUKY)
      "! or a quantity (QUAN, referencing a UNIT): the component of the
      "! same structure that holds the currency or the unit
      BEGIN OF ty_s_ref_field,
        name     TYPE string,
        currency TYPE abap_bool,
      END OF ty_s_ref_field.

    "! the core:require of the types the ui5_binding_* methods name: the
    "! aliases DateType, TimeType, FloatType, IntType, CurrType and
    "! UnitType. Set it once on the View or on any control above the bound
    "! ones - the aliases work on UI5 1.71 and on 2.x, where the global
    "! names of the types are gone
    CLASS-METHODS ui5_get_type_require
      RETURNING
        VALUE(result) TYPE string.

    "! the type alias of ui5_get_type_require( ) for an ABAP type kind
    "! (cl_abap_typedescr=>typekind_*) - empty for a kind that is shown as
    "! it is (characters, NUMC, strings, ...). check_currency / check_unit
    "! choose CurrType / UnitType for an amount or a quantity whose
    "! currency or unit is bound beside it
    CLASS-METHODS ui5_get_model_type
      IMPORTING
        type_kind      TYPE clike
        check_currency TYPE abap_bool DEFAULT abap_false
        check_unit     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)  TYPE string.

    "! the formatOptions that go with ui5_get_model_type( ), as a binding
    "! object literal: the source pattern of a date or a time as the model
    "! carries it (yyyy-MM-dd, HH:mm:ss), the decimals of a packed number,
    "! the grouping of every number, no measure for an amount or a
    "! quantity. Empty when the kind has no type
    CLASS-METHODS ui5_get_format_options
      IMPORTING
        type_kind      TYPE clike
        decimals       TYPE i         DEFAULT 0
        check_currency TYPE abap_bool DEFAULT abap_false
        check_unit     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)  TYPE string.

    "! the binding of path with the type and the format options of an ABAP
    "! type kind - {path} when the kind has no type. currency_path /
    "! unit_path bind the currency or the unit as the second part of a
    "! Currency / Unit type. The types are the aliases of
    "! ui5_get_type_require( ), which the view has to carry
    CLASS-METHODS ui5_binding_by_kind
      IMPORTING
        path          TYPE clike
        type_kind     TYPE clike
        decimals      TYPE i     DEFAULT 0
        currency_path TYPE clike OPTIONAL
        unit_path     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! the binding of path with the type of val - val is only described,
    "! never read: a field of the bound attribute, or of a row of the same
    "! type for a relative path in a table template. A TIMESTAMP or a
    "! TIMESTAMPL travels as an ISO text and stays {path}
    CLASS-METHODS ui5_binding_typed
      IMPORTING
        path          TYPE clike
        val           TYPE any
        currency_path TYPE clike OPTIONAL
        unit_path     TYPE clike OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! the binding of the component comp of struc with a path relative to
    "! the row (`PRICE`) - for a cell of a table template. An amount or a
    "! quantity whose reference field the DDIC names in the same structure
    "! is bound with it as Currency / Unit (rtti_get_ref_field)
    CLASS-METHODS ui5_binding_typed_comp
      IMPORTING
        struc         TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the reference field of the component comp of struc as the DDIC has
    "! it - empty for a type that is no DDIC structure, a reference field
    "! outside struc, and always on ABAP Cloud and in the transpiled
    "! runtime (DDFIELDS is not released)
    CLASS-METHODS rtti_get_ref_field
      IMPORTING
        struc         TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_ref_field.

  PROTECTED SECTION.

    CLASS-METHODS rtti_get_class_descr_on_cloud
      IMPORTING
        classname     TYPE clike
      RETURNING
        VALUE(result) TYPE string.


    CLASS-METHODS msg_get_internal
      IMPORTING
        val           TYPE any
        " the RAP-shape check of a structure is a property of its TYPE - a
        " table decides it once for its rows (msg_get_internal_tab) and hands
        " the answer down, instead of asking for every row
        iv_check_rap  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS check_is_rap_struct
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS msg_get_rap
      IMPORTING
        val           TYPE any
        entity_name   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_rap_row
      IMPORTING
        val         TYPE any
        entity_name TYPE string OPTIONAL
      EXPORTING
        messages    TYPE ty_t_msg
        is_row      TYPE abap_bool.

    CLASS-METHODS msg_get_rap_element
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_state_area
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_action
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_pid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_cid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_tky
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_flatten
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS get_comp_str
      IMPORTING
        val           TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS scan_flag_prefix
      IMPORTING
        val           TYPE any
        prefix        TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS msg_get_rap_meta
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS msg_get_rap_fail_text
      IMPORTING
        cause         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    " The base value of an IF_ABAP_BEHV=>T_FAIL_CAUSE value, from its name;
    " -1 for a name this release does not know.
    CLASS-METHODS msg_get_rap_cause_value
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    " What a rendered box stays inside. A data dump is a diagnostic, not a
    " report: a message box that carries 10.000 rows or follows a reference
    " graph until it runs out of stack helps nobody, and the roundtrip pays
    " for every character of it. Both limits are announced in the output
    " rather than applied silently.
    CONSTANTS cv_data_max_rows  TYPE i VALUE 100.
    CONSTANTS cv_data_max_depth TYPE i VALUE 5.
    " the headline is one line of a message box - what does not fit there is
    " in the details anyway
    CONSTANTS cv_data_max_text  TYPE i VALUE 200.

    "! Any elementary value as its text, and never an exception.
    CLASS-METHODS data_get_string
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS _set_e071k
      IMPORTING
        ir_data       TYPE REF TO data
        iv_tabname    TYPE string
        is_transport  TYPE ty_s_transport
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS _set_e071
      IMPORTING
        iv_tabname    TYPE string
        is_transport  TYPE ty_s_transport
      RETURNING
        VALUE(result) TYPE REF TO data.

    CLASS-METHODS _get_e071k_tabkey
      IMPORTING
        line             TYPE any
        dfies            TYPE ty_t_dfies
      RETURNING
        VALUE(rv_tabkey) TYPE trobj_name.

    CLASS-METHODS _read_e070
      CHANGING
        mt_data TYPE ty_t_data.

    CLASS-METHODS set_mandt
      IMPORTING
        ir_data TYPE REF TO data.

    CLASS-METHODS rtti_get_t_attri_on_prem
      IMPORTING
        tabname       TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_dfies.

    CLASS-METHODS rtti_get_t_attri_on_cloud
      IMPORTING
        tabname       TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_dfies ##NEEDED.

  PRIVATE SECTION.

    " SAP language key : ISO 639-1 code of the common languages, read by
    " lang_sap_to_iso and lang_iso_to_sap before T002 is asked. The SAP key
    " is case-sensitive - lower-case keys are other languages (c Catalan,
    " i Indonesian, ...) and must never be upper-cased onto this list
    CONSTANTS cv_lang_map TYPE string VALUE `0:sr;1:zh;2:th;3:ko;4:ro;5:sl;6:hr;7:ms;8:uk;9:et;A:ar;B:he;C:cs;D:de;E:en;F:fr;G:el;H:hu;I:it;J:ja;K:da;L:pl;M:zf;N:nl;O:no;P:pt;Q:sk;R:ru;S:es;T:tr;U:fi;V:sv;W:bg;X:lt;Y:lv`.

    " barcode_gs1_*: one row per application identifier (or per three-digit
    " prefix of the four-digit measure/amount AIs)
    TYPES:
      BEGIN OF ty_s_gs1_rule,
        prefix   TYPE string,
        ai_len   TYPE i,
        " fixed length of the data field, or its maximum when var = abap_true
        len      TYPE i,
        var      TYPE abap_bool,
        numeric  TYPE abap_bool,
        title    TYPE string,
        is_date  TYPE abap_bool,
        " the fourth AI digit is the number of implied decimal places
        decimals TYPE abap_bool,
        " the data field is a GS1 key ending with a check digit
        check    TYPE abap_bool,
      END OF ty_s_gs1_rule.
    TYPES ty_t_gs1_rule TYPE STANDARD TABLE OF ty_s_gs1_rule WITH DEFAULT KEY.

    CLASS-DATA gt_gs1_rule TYPE ty_t_gs1_rule.



    " hash_string: the dynamic call raised once in this roll area, so the
    " class is absent here - the text answers from then on without a
    " raise per call (two per roundtrip)
    CLASS-DATA gv_hash_absent TYPE abap_bool.

    " rtti_check_class_impl_intf, cached per class and interface the way
    " the existence check is: it is asked on every app start, and each
    " answer was TWO describes of the same class (the existence check and
    " its own) - one describe now, and none on the next start of the same
    " app in this roll area
    TYPES:
      BEGIN OF ty_s_class_impl_intf,
        name   TYPE string,
        intf   TYPE string,
        result TYPE abap_bool,
      END OF ty_s_class_impl_intf.
    CLASS-DATA gt_class_impl_intf TYPE HASHED TABLE OF ty_s_class_impl_intf WITH UNIQUE KEY name intf.

    " the character set c_escape_xml guards against, concatenated once per
    " roll area instead of once per attribute value. Lazily filled on first
    " use - a public class_constructor is the alternative and a known trap
    CLASS-DATA gv_xml_escape_specials TYPE string.
    CLASS-DATA gv_xml_escape_controls TYPE string.


    CLASS-METHODS rtti_get_classes_intf_cloud
      IMPORTING
        val              TYPE clike
        read_description TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE ty_t_classes.

    CLASS-METHODS rtti_get_classes_intf_std
      IMPORTING
        val              TYPE clike
        read_description TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)    TYPE ty_t_classes.

    CLASS-METHODS rtti_get_dtel_texts_by_ddic
      IMPORTING
        name        TYPE string
      EXPORTING
        texts       TYPE ty_s_data_element_text
        do_fallback TYPE abap_bool.

    CLASS-METHODS rtti_get_dtel_texts_by_xco
      IMPORTING
        name        TYPE string
      EXPORTING
        texts       TYPE ty_s_data_element_text
        do_fallback TYPE abap_bool.

    TYPES:
      BEGIN OF ty_s_bool_cache,
        typedescr TYPE REF TO cl_abap_typedescr,
        is_bool   TYPE abap_bool,
      END OF ty_s_bool_cache.

    CLASS-DATA mt_bool_cache TYPE HASHED TABLE OF ty_s_bool_cache WITH UNIQUE KEY typedescr.

    TYPES:
      BEGIN OF ty_s_attri_cache,
        absolute_name TYPE string,
        o_struct      TYPE REF TO cl_abap_structdescr,
        t_attri       TYPE cl_abap_structdescr=>component_table,
      END OF ty_s_attri_cache.

    CLASS-DATA mt_attri_cache TYPE HASHED TABLE OF ty_s_attri_cache WITH UNIQUE KEY absolute_name.

    " answers of rtti_check_class_exists, per roll area - the repository
    " lookup behind it is not free and the same names are asked again and
    " again by callers that probe for an optional class on every call.
    " A class created at runtime after a negative answer is the one caller
    " this cache can mislead, within one roll area only - same trade as
    " gv_check_cloud below
    TYPES:
      BEGIN OF ty_s_class_exists,
        name   TYPE string,
        exists TYPE abap_bool,
      END OF ty_s_class_exists.

    CLASS-DATA gt_class_exists TYPE HASHED TABLE OF ty_s_class_exists WITH UNIQUE KEY name.

    CLASS-METHODS filter_get_sql_cond_by_range
      IMPORTING
        fieldname     TYPE clike
        range         TYPE ty_s_range
      RETURNING
        VALUE(result) TYPE string.

    CLASS-DATA gv_check_cloud TYPE abap_bool.
    CLASS-DATA gv_check_cloud_cached TYPE abap_bool.

    " Guards uuid_get_c32 against re-entering itself through the exception it
    " raises (z2ui5_cx_utk_util_error reads a uuid for its full report).
    CLASS-DATA gv_uuid_failed TYPE abap_bool.

    " the zone trimmed - raises when it is longer than the six characters
    " of an SAP time zone key: `Europe/Berlin` was cut to `Europe`
    CLASS-METHODS time_check_zone
      IMPORTING
        tz            TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS check_msg_container
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " a token template of filter_get_token_range_mapping with {LOW} and
    " {HIGH} filled in as written
    CLASS-METHODS filter_token_fill
      IMPORTING
        template      TYPE string
        low           TYPE string
        high          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    " hash_string with the digest class named by the caller, INITIAL when
    " that class cannot answer - the test class reaches that branch through
    " a class that does not exist
    CLASS-METHODS hash_string_by_class
      IMPORTING
        val           TYPE clike
        classname     TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! the public attributes of an object that carry a message part (TEXT,
    "! TYPE, MSGV1 ...), mapped over is_msg - see msg_map
    CLASS-METHODS msg_get_by_oref_attri
      IMPORTING
        io_obj        TYPE REF TO object
        is_msg        TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    "! the rows of a table, the RAP shape decided on the first structured row
    CLASS-METHODS msg_get_internal_tab
      IMPORTING
        it_tab        TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    " The control characters below U+0020 that c_escape_json has no short
    " escape for (all but tab, line feed and carriage return), and every
    " character it escapes at all - built once, on first use: the control
    " half needs the codepage API, see gv_xml_escape_specials.
    CLASS-DATA gv_json_ctrl     TYPE string.
    CLASS-DATA gv_json_specials TYPE string.

    " Splits CSV text into rows of cells, RFC 4180: a cell may be wrapped in
    " double quotes and then carry the separator, a line break and a doubled
    " quote. Rows end with CRLF, LF or CR. Empty rows are left out.
    TYPES ty_t_csv_rows TYPE STANDARD TABLE OF string_table WITH DEFAULT KEY.

    CLASS-METHODS csv_split_rows
      IMPORTING
        val           TYPE string
        separator     TYPE string DEFAULT `;`
      RETURNING
        VALUE(result) TYPE ty_t_csv_rows.

    " Reads a quoted cell: pos stands on the opening quote and is moved
    " behind the closing one; a doubled quote inside is one quote.
    CLASS-METHODS csv_read_quoted
      IMPORTING
        val  TYPE string
      CHANGING
        pos  TYPE i
        cell TYPE string.

    " The text without the byte order mark Excel's "CSV UTF-8" starts a
    " file with.
    CLASS-METHODS csv_strip_bom
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    " A header cell as a component name: letters, digits and underscores,
    " not empty, not starting with a digit, at most 30 characters.
    CLASS-METHODS csv_get_column_name
      IMPORTING
        val           TYPE string
        index         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    " One CSV cell: wrapped in double quotes when it carries the separator,
    " a quote or a line break, quotes doubled.
    CLASS-METHODS csv_escape_cell
      IMPORTING
        val           TYPE string
        separator     TYPE string DEFAULT `;`
      RETURNING
        VALUE(result) TYPE string.

    " The option that selects the complement: EQ <-> NE, LT <-> GE, LE <-> GT,
    " CP <-> NP, BT <-> NB. Any other option comes back as it is.
    CLASS-METHODS filter_option_negate
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " A value as an Open SQL character literal for a dynamic WHERE: in
    " single quotes, a quote inside doubled.
    CLASS-METHODS filter_sql_quote
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    " codepage: the IANA name CL_ABAP_CONV_CODEPAGE takes; encoding: the
    " name or SAP code page number CL_ABAP_CONV_IN_CE takes. invalid is set
    " when a converter ran and rejected the bytes; no converter at all
    " raises UNSUPPORTED_CODEPAGE_API.
    CLASS-METHODS conv_get_string_by_xstring_cp
      IMPORTING
        val      TYPE xstring
        codepage TYPE string
        encoding TYPE string
      EXPORTING
        result   TYPE string
        invalid  TYPE abap_bool.

    " the text half of itab_filter_check_field: abap_true when text holds
    " search - upper case already when ignore_case is set
    CLASS-METHODS itab_filter_check_text
      IMPORTING
        !text         TYPE string
        search        TYPE string
        ignore_case   TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the bytes of a percent-encoded text (a data URI payload): an escape is
    " its byte, the text between escapes its UTF-8 bytes; `+` is a plus
    CLASS-METHODS conv_get_xstring_by_percent
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.



    "! Whether a stored S-RTTI document names no class but the S-RTTI ones:
    "! CALL TRANSFORMATION creates an object of every class the document
    "! names, and a document read back from the database was written by
    "! whoever could write that row
    CLASS-METHODS xml_srtti_check_classes
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.
ENDCLASS.

CLASS z2ui5_cl_utk_util_context IMPLEMENTATION.

  METHOD class_constructor.

    cv_char_util_newline        = cl_abap_char_utilities=>newline.
    cv_char_util_cr_lf          = cl_abap_char_utilities=>cr_lf.
    cv_char_util_horizontal_tab = cl_abap_char_utilities=>horizontal_tab.
    cv_char_util_charsize       = cl_abap_char_utilities=>charsize.
    cv_format_e_xml_attr        = cl_abap_format=>e_xml_attr.

    cv_typedescr_typekind_table      = cl_abap_typedescr=>typekind_table.
    cv_typedescr_typekind_dref       = cl_abap_typedescr=>typekind_dref.
    cv_typedescr_typekind_oref       = cl_abap_typedescr=>typekind_oref.
    cv_typedescr_typekind_struct1    = cl_abap_typedescr=>typekind_struct1.
    cv_typedescr_typekind_struct2    = cl_abap_typedescr=>typekind_struct2.
    cv_typedescr_typekind_date       = cl_abap_typedescr=>typekind_date.
    cv_typedescr_typekind_time       = cl_abap_typedescr=>typekind_time.
    cv_typedescr_typekind_packed     = cl_abap_typedescr=>typekind_packed.
    cv_typedescr_typekind_char       = cl_abap_typedescr=>typekind_char.
    cv_typedescr_typekind_num        = cl_abap_typedescr=>typekind_num.
    cv_typedescr_typekind_string     = cl_abap_typedescr=>typekind_string.
    cv_typedescr_typekind_hex        = cl_abap_typedescr=>typekind_hex.
    cv_typedescr_typekind_xstring    = cl_abap_typedescr=>typekind_xstring.
    cv_typedescr_kind_struct         = cl_abap_typedescr=>kind_struct.
    cv_typedescr_kind_elem           = cl_abap_typedescr=>kind_elem.
    cv_typedescr_kind_ref            = cl_abap_typedescr=>kind_ref.
    cv_objectdescr_public            = cl_abap_objectdescr=>public.

  ENDMETHOD.

  METHOD boolean_abap_2_json.
      DATA temp15 TYPE string.

    IF boolean_check_by_data( val ) IS NOT INITIAL.

      IF val = abap_true.
        temp15 = `true`.
      ELSE.
        temp15 = `false`.
      ENDIF.
      result = temp15.
    ELSE.
      result = val.
    ENDIF.

  ENDMETHOD.

  METHOD boolean_check_by_data.
        DATA lo_descr TYPE REF TO cl_abap_typedescr.
        FIELD-SYMBOLS <ls_bool_cache> TYPE z2ui5_cl_utk_util_context=>ty_s_bool_cache.
        DATA temp16 TYPE z2ui5_cl_utk_util_context=>ty_s_bool_cache.

    TRY.

        lo_descr = cl_abap_elemdescr=>describe_by_data( val ).

        " all supported boolean types are character-like flags, this check
        " filters out every other type before the cache lookup
        IF lo_descr->type_kind <> cl_abap_typedescr=>typekind_char.
          RETURN.
        ENDIF.

        " type descriptors are singletons, so the reference identifies the
        " type without converting/hashing the absolute name on every call

        READ TABLE mt_bool_cache WITH KEY typedescr = lo_descr ASSIGNING <ls_bool_cache>.
        IF sy-subrc = 0.
          result = <ls_bool_cache>-is_bool.
          RETURN.
        ENDIF.

        result = boolean_check_by_name( lo_descr->get_relative_name( ) ).


        CLEAR temp16.
        temp16-typedescr = lo_descr.
        temp16-is_bool = result.
        INSERT temp16 INTO TABLE mt_bool_cache.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD boolean_check_by_name.

    CASE val.
      WHEN `ABAP_BOOL`
          OR `XSDBOOLEAN`
          OR `FLAG`
          OR `XFLAG`
          OR `XFELD`
          OR `ABAP_BOOLEAN`
          OR `WDY_BOOLEAN`
          OR `BOOLE_D`
          OR `OS_BOOLEAN`.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD conv_copy_ref_data.

    FIELD-SYMBOLS <from>   TYPE data.
    FIELD-SYMBOLS <result> TYPE data.

    IF rtti_check_ref_data( from ) IS NOT INITIAL.
      ASSIGN from->* TO <from>.
      IF <from> IS NOT ASSIGNED.
        " unbound data reference - nothing to copy, return an initial reference
        RETURN.
      ENDIF.
    ELSE.
      ASSIGN from TO <from>.
    ENDIF.
    CREATE DATA result LIKE <from>.
    ASSIGN result->* TO <result>.

    <result> = <from>.

  ENDMETHOD.

  METHOD conv_get_xstring_by_data_uri.

    result = conv_get_file_by_data_uri( val )-content.

  ENDMETHOD.

  METHOD conv_get_file_by_data_uri.

    DATA lv_header TYPE string.
    DATA lv_data   TYPE string.

    DATA temp17 TYPE string.
    DATA lv_val LIKE temp17.
    DATA lv_base64 LIKE abap_true.
      TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp1.
      DATA temp18 LIKE LINE OF lt_part.
      DATA lr_part LIKE REF TO temp18.
        DATA lv_part TYPE string.
    temp17 = val.

    lv_val = temp17.
    IF lv_val NS `,`.
      " a bare base64 payload, without the `data:...;base64,` prefix - the
      " SPLIT put the whole value into the metadata half and the payload
      " decoded to an empty xstring without a word
      result-content = conv_decode_x_base64( lv_val ).
      RETURN.
    ENDIF.
    SPLIT lv_val AT `,` INTO lv_header lv_data.

    " data:[<mime type>][;charset=...][;base64] - the payload used to be
    " base64-decoded whatever the header said, so a percent-encoded one
    " (`data:text/plain,a%20b`) came out as garbage

    lv_base64 = abap_true.
    IF strlen( lv_header ) >= 5 AND to_lower( lv_header(5) ) = `data:`.
      lv_base64 = abap_false.


      SPLIT substring( val = lv_header
                       off = 5 ) AT `;` INTO TABLE lt_part.


      LOOP AT lt_part REFERENCE INTO lr_part.

        lv_part = to_lower( c_trim( lr_part->* ) ).
        IF sy-tabix = 1.
          result-mime_type = lv_part.
        ELSEIF lv_part = `base64`.
          lv_base64 = abap_true.
        ENDIF.
      ENDLOOP.
    ENDIF.

    IF lv_base64 = abap_true.
      result-content = conv_decode_x_base64( lv_data ).
    ELSE.
      result-content = conv_get_xstring_by_percent( lv_data ).
    ENDIF.

    IF ( result-mime_type IS INITIAL OR result-mime_type = `application/octet-stream` )
        AND file_name IS NOT INITIAL.
      result-mime_type = file_get_mimetype( file_name ).
    ENDIF.

  ENDMETHOD.

  METHOD conv_get_xstring_by_percent.

    " the bytes as hex digits, converted in one step at the end - a byte
    " string has no expression that appends to it (see url_decode)
    DATA lv_hex TYPE string.
    DATA lv_run TYPE string.
    DATA lv_x   TYPE x LENGTH 1.

    DATA lv_len TYPE i.
    DATA lv_pos TYPE i.
      DATA lv_char TYPE string.
      DATA lv_code TYPE string.
          DATA lv_run_x TYPE xstring.
    lv_len = strlen( val ).

    lv_pos = 0.
    WHILE lv_pos < lv_len.

      lv_char = substring( val = val
                                 off = lv_pos
                                 len = 1 ).

      lv_code = ``.
      IF lv_char = `%` AND lv_pos + 2 < lv_len.
        lv_code = to_upper( substring( val = val
                                       off = lv_pos + 1
                                       len = 2 ) ).
      ENDIF.
      IF lv_code IS NOT INITIAL AND lv_code CO `0123456789ABCDEF`.
        IF lv_run IS NOT INITIAL.

          lv_run_x = conv_get_xstring_by_string( lv_run ).
          lv_hex = |{ lv_hex }{ lv_run_x }|.
          CLEAR lv_run.
        ENDIF.
        lv_x = lv_code.
        lv_hex = |{ lv_hex }{ lv_x }|.
        lv_pos = lv_pos + 3.
        CONTINUE.
      ENDIF.
      lv_run = lv_run && lv_char.
      lv_pos = lv_pos + 1.
    ENDWHILE.
    IF lv_run IS NOT INITIAL.
      lv_run_x = conv_get_xstring_by_string( lv_run ).
      lv_hex = |{ lv_hex }{ lv_run_x }|.
    ENDIF.

    result = lv_hex.

  ENDMETHOD.

  METHOD c_trim.
      DATA lv_before LIKE result.

    result = val.
    " spaces and tabs alternate at either end (`\t \tx`) - one pass of each
    " leaves the inner layer standing, so strip until nothing changes. No
    " fixed number of passes: ten left the eleventh layer of a padded value
    " standing. Every pass that changes something shortens the string, so
    " the loop ends
    DO.

      lv_before = result.
      result = shift_left( shift_right( result ) ).
      result = shift_right( val = result
                            sub = cv_char_util_horizontal_tab ).
      result = shift_left( val = result
                           sub = cv_char_util_horizontal_tab ).
      IF result = lv_before.
        EXIT.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD c_trim_lower.

    result = to_lower( c_trim( val ) ).

  ENDMETHOD.

  METHOD c_trim_upper.

    result = to_upper( c_trim( val ) ).

  ENDMETHOD.

  METHOD filter_itab.

    " the same filter as itab_filter_by_t_range - a field whose range is
    " empty keeps every row there too
    itab_filter_by_t_range( EXPORTING val = filter
                            CHANGING  tab = val ).

  ENDMETHOD.

  METHOD filter_get_multi_by_data.

    DATA temp19 TYPE abap_component_tab.
    DATA temp21 LIKE LINE OF temp19.
    DATA lr_comp LIKE REF TO temp21.
      DATA temp20 TYPE z2ui5_cl_utk_util_context=>ty_s_filter_multi.
    temp19 = rtti_get_t_attri_by_any( val ).


    LOOP AT temp19 REFERENCE INTO lr_comp.

      CLEAR temp20.
      temp20-name = lr_comp->name.
      INSERT temp20 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD filter_get_token_range_mapping.

    DATA temp21 TYPE z2ui5_cl_utk_util_context=>ty_t_name_value.
    DATA temp22 LIKE LINE OF temp21.
    CLEAR temp21.

    temp22-n = `EQ`.
    temp22-v = `={LOW}`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `LT`.
    temp22-v = `<{LOW}`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `LE`.
    temp22-v = `<={LOW}`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `GT`.
    temp22-v = `>{LOW}`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `GE`.
    temp22-v = `>={LOW}`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `CP`.
    temp22-v = `*{LOW}*`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `BT`.
    temp22-v = `{LOW}...{HIGH}`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `NB`.
    temp22-v = `!({LOW}...{HIGH})`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `NE`.
    temp22-v = `!(={LOW})`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `NP`.
    temp22-v = `!(*{LOW}*)`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `!<leer>`.
    temp22-v = `!(<leer>)`.
    INSERT temp22 INTO TABLE temp21.
    temp22-n = `<leer>`.
    temp22-v = `<leer>`.
    INSERT temp22 INTO TABLE temp21.
    result = temp21.

  ENDMETHOD.

  METHOD filter_get_token_t_by_range_t.

    DATA lt_mapping TYPE z2ui5_cl_utk_util_context=>ty_t_name_value.
    DATA lt_tab TYPE ty_t_range.
    FIELD-SYMBOLS <lt_source> TYPE ANY TABLE.
    FIELD-SYMBOLS <ls_range> TYPE ty_s_range.
    FIELD-SYMBOLS <lv_part> TYPE any.
      DATA lv_index TYPE i.
      FIELD-SYMBOLS <ls_source> TYPE ANY.
    DATA temp23 LIKE LINE OF lt_tab.
    DATA lr_row LIKE REF TO temp23.
      DATA lv_option TYPE string.
      DATA lv_value TYPE string.
      DATA temp24 TYPE string.
      DATA temp25 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
        FIELD-SYMBOLS <temp26> LIKE LINE OF lt_mapping.
        DATA temp27 LIKE sy-tabix.
        DATA temp28 TYPE string.
      DATA temp29 TYPE z2ui5_cl_utk_util_context=>ty_s_token.
    lt_mapping = filter_get_token_range_mapping( ).



    itab_corresponding( EXPORTING val = val
                        CHANGING  tab = lt_tab ).

    " LOW / HIGH again from the source row, through data_get_string: the
    " move into the string fields above wrote a number the way a MOVE does
    " - sign behind it and padded (`5- `), so a select-option on an integer
    " field showed `=42 ` and `5-...10 `
    " UNASSIGN + IS ASSIGNED, not sy-subrc, in the loop (#1937)



    ASSIGN val TO <lt_source>.
    IF <lt_source> IS ASSIGNED.

      lv_index = 0.

      LOOP AT <lt_source> ASSIGNING <ls_source>.
        lv_index = lv_index + 1.
        UNASSIGN <ls_range>.
        READ TABLE lt_tab INDEX lv_index ASSIGNING <ls_range>.
        IF <ls_range> IS NOT ASSIGNED.
          EXIT.
        ENDIF.
        UNASSIGN <lv_part>.
        ASSIGN COMPONENT `LOW` OF STRUCTURE <ls_source> TO <lv_part>.
        IF <lv_part> IS ASSIGNED.
          <ls_range>-low = data_get_string( <lv_part> ).
        ENDIF.
        UNASSIGN <lv_part>.
        ASSIGN COMPONENT `HIGH` OF STRUCTURE <ls_source> TO <lv_part>.
        IF <lv_part> IS ASSIGNED.
          <ls_range>-high = data_get_string( <lv_part> ).
        ENDIF.
      ENDLOOP.
    ENDIF.



    LOOP AT lt_tab REFERENCE INTO lr_row.

      " an option the mapping does not know - initial (a row appended with
      " sign and low only) or lower-case - used to raise a raw
      " CX_SY_ITAB_LINE_NOT_FOUND out of the whole call; it renders as the
      " equality token, which is what a range row without an option means


      lv_option = to_upper( lr_row->option ).

      CLEAR temp24.

      READ TABLE lt_mapping INTO temp25 WITH KEY n = lv_option.
      IF sy-subrc = 0.
        temp24 = temp25-v.
      ENDIF.
      lv_value = temp24. "#EC CI_SORTSEQ
      IF lv_value IS INITIAL.


        temp27 = sy-tabix.
        READ TABLE lt_mapping WITH KEY n = `EQ` ASSIGNING <temp26>.
        sy-tabix = temp27.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_value = <temp26>-v. "#EC CI_SORTSEQ
      ENDIF.
      IF ( lv_option = `CP` OR lv_option = `NP` ) AND lr_row->low CA `*`.
        " LOW is a pattern already - wrapping it in the template's asterisks
        " would turn `abc*` into `*abc**`

        IF lv_option = `CP`.
          temp28 = lr_row->low.
        ELSE.
          temp28 = |!({ lr_row->low })|.
        ENDIF.
        lv_value = temp28.
      ELSE.
        lv_value = filter_token_fill( template = lv_value
                                      low      = lr_row->low
                                      high     = lr_row->high ).
      ENDIF.

      " an excluding row must not render like its including twin - negate the
      " token so the MultiInput shows the filter's real meaning
      IF lr_row->sign = `E`.
        lv_value = |!({ lv_value })|.
      ENDIF.


      CLEAR temp29.
      temp29-key = lv_value.
      temp29-text = lv_value.
      temp29-visible = abap_true.
      temp29-editable = abap_true.
      INSERT temp29 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD itab_filter_by_val.
    " TRANSPILER NOTE: ABAP CS is always case-insensitive, so the two match
    " branches below differ deliberately: ignore_case = abap_true uses
    " to_upper + CS (JS: toLowerCase().includes(toLowerCase())), the default
    " uses find( ) for a genuinely case-sensitive match (JS: plain includes()).
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.
    FIELD-SYMBOLS <kept>  TYPE STANDARD TABLE.
    " the components that hold text: by position without a field list, by
    " name with one
    TYPES temp2 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_index TYPE temp2.
    DATA lt_name  TYPE string_table.
    DATA lv_whole_row TYPE abap_bool.
    DATA lr_kept TYPE REF TO data.

    DATA temp30 TYPE string.
    DATA lv_search LIKE temp30.
      DATA lv_index TYPE i.
      DATA temp31 LIKE LINE OF fields.
      DATA lr_field LIKE REF TO temp31.
      DATA lv_check_found LIKE abap_false.
      DATA temp32 LIKE LINE OF lt_index.
      DATA lr_index LIKE REF TO temp32.
      DATA temp33 LIKE LINE OF lt_name.
      DATA lr_name LIKE REF TO temp33.
    IF ignore_case = abap_true.
      temp30 = to_upper( val ).
    ELSE.
      temp30 = val.
    ENDIF.

    lv_search = temp30.
    " an empty search is no filter: every row stays. Said here rather than
    " left to the match below - whether find( ) or CS reports a hit for an
    " empty substring is not something to build on, and a row with nothing
    " printable in it (only a table of children, only a reference) matched
    " nothing and was deleted
    IF lv_search IS INITIAL.
      RETURN.
    ENDIF.

    " Which component holds text is a property of the line type: decided
    " once, on the first row, instead of describing every cell of every
    " row - this runs on every search keystroke over the whole table. A
    " table, a deep structure or a reference cannot go into a string
    " template - such a component holds no text to match
    READ TABLE tab INDEX 1 ASSIGNING <row>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF fields IS INITIAL.

      lv_index = 1.
      DO.
        ASSIGN COMPONENT lv_index OF STRUCTURE <row> TO <field>.
        IF sy-subrc <> 0.
          EXIT.
        ENDIF.
        IF rtti_check_printable( <field> ) = abap_true.
          INSERT lv_index INTO TABLE lt_index.
        ENDIF.
        lv_index = lv_index + 1.
      ENDDO.
      " elementary line type (e.g. string_table) has no components -
      " match against the whole line instead of deleting every row
      IF lv_index = 1.
        lv_whole_row = rtti_check_printable( <row> ).
      ENDIF.
    ELSE.


      LOOP AT fields REFERENCE INTO lr_field.
        ASSIGN COMPONENT lr_field->* OF STRUCTURE <row> TO <field>.
        IF sy-subrc = 0 AND rtti_check_printable( <field> ) = abap_true.
          INSERT lr_field->* INTO TABLE lt_name.
        ENDIF.
      ENDLOOP.
    ENDIF.

    " the matching rows go into a copy - a DELETE ... INDEX per dropped row
    " shifted the rest of the table every time
    CREATE DATA lr_kept LIKE tab.
    ASSIGN lr_kept->* TO <kept>.

    LOOP AT tab ASSIGNING <row>.


      lv_check_found = abap_false.
      IF lv_whole_row = abap_true.
        lv_check_found = itab_filter_check_text( text        = |{ <row> }|
                                                 search      = lv_search
                                                 ignore_case = ignore_case ).
      ENDIF.


      LOOP AT lt_index REFERENCE INTO lr_index.
        ASSIGN COMPONENT lr_index->* OF STRUCTURE <row> TO <field>.
        IF itab_filter_check_text( text        = |{ <field> }|
                                   search      = lv_search
                                   ignore_case = ignore_case ) = abap_true.
          lv_check_found = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.


      LOOP AT lt_name REFERENCE INTO lr_name.
        ASSIGN COMPONENT lr_name->* OF STRUCTURE <row> TO <field>.
        IF itab_filter_check_text( text        = |{ <field> }|
                                   search      = lv_search
                                   ignore_case = ignore_case ) = abap_true.
          lv_check_found = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF lv_check_found = abap_true.
        INSERT <row> INTO TABLE <kept>.
      ENDIF.

    ENDLOOP.

    IF lines( <kept> ) <> lines( tab ).
      tab = <kept>.
    ENDIF.

  ENDMETHOD.

  METHOD itab_get_csv_by_itab.
    FIELD-SYMBOLS <tab>   TYPE table.
    FIELD-SYMBOLS <row>   TYPE any.
    FIELD-SYMBOLS <field> TYPE any.
    DATA lt_lines TYPE string_table.
    DATA lt_cells TYPE string_table.
    " the component per column, empty for a column without text
    DATA lt_names TYPE string_table.
    DATA temp34 TYPE REF TO cl_abap_tabledescr.
    DATA tab LIKE temp34.
    DATA temp35 TYPE REF TO cl_abap_structdescr.
    DATA struc LIKE temp35.
    DATA temp36 TYPE abap_component_view_tab.
    DATA temp22 LIKE LINE OF temp36.
    DATA lr_comp LIKE REF TO temp22.
      DATA temp37 TYPE string.
    DATA temp1 TYPE string.
      DATA temp38 LIKE LINE OF lt_names.
      DATA lr_name LIKE REF TO temp38.
      DATA temp2 TYPE string.

    ASSIGN val TO <tab>.

    temp34 ?= cl_abap_typedescr=>describe_by_data( <tab> ).

    tab = temp34.


    temp35 ?= tab->get_table_line_type( ).

    struc = temp35.

    " the included view, not get_components( ): an include (a DDIC
    " table's .INCLUDE, an append, INCLUDE TYPE) is ONE nameless component
    " there, so the header had an empty cell where the rows had one cell
    " per field of the include, and every column behind it shifted. The
    " kind is a property of the line type - decided here once per column,
    " not described again for every cell. A table, a structure or a
    " reference has no text - in a string template it is a runtime error,
    " so its cell stays empty

    temp36 = struc->get_included_view( ).


    LOOP AT temp36 REFERENCE INTO lr_comp.
      INSERT csv_escape_cell( lr_comp->name ) INTO TABLE lt_cells.

      IF lr_comp->type->kind = cl_abap_typedescr=>kind_elem.
        temp37 = lr_comp->name.
      ELSE.
        CLEAR temp37.
      ENDIF.
      INSERT temp37 INTO TABLE lt_names.
    ENDLOOP.

    temp1 = concat_lines_of( table = lt_cells sep = `;` ).
    INSERT temp1 INTO TABLE lt_lines.

    LOOP AT <tab> ASSIGNING <row>.

      CLEAR lt_cells.


      LOOP AT lt_names REFERENCE INTO lr_name.
        IF lr_name->* IS INITIAL.
          INSERT `` INTO TABLE lt_cells.
          CONTINUE.
        ENDIF.
        ASSIGN COMPONENT lr_name->* OF STRUCTURE <row> TO <field>.
        " the value as it is - a separator, a quote or a line break inside
        " it is quoted, not replaced
        INSERT csv_escape_cell( |{ <field> }| ) INTO TABLE lt_cells.
      ENDLOOP.

      temp2 = concat_lines_of( table = lt_cells sep = `;` ).
      INSERT temp2 INTO TABLE lt_lines.
    ENDLOOP.

    result = concat_lines_of( table = lt_lines
                              sep   = cv_char_util_cr_lf ).
  ENDMETHOD.

  METHOD itab_get_itab_by_csv.
    DATA lt_comp TYPE cl_abap_structdescr=>component_table.
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    DATA lr_row TYPE REF TO data.
    DATA lt_names TYPE string_table.
    FIELD-SYMBOLS <field> TYPE any.

    DATA lt_rows TYPE z2ui5_cl_utk_util_context=>ty_t_csv_rows.
    DATA lt_cols LIKE LINE OF lt_rows.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_rows.
    DATA temp24 LIKE sy-tabix.
    DATA lv_last TYPE i.
    FIELD-SYMBOLS <temp39> LIKE LINE OF lt_cols.
    DATA temp40 LIKE sy-tabix.
    DATA temp41 LIKE LINE OF lt_cols.
    DATA lr_col LIKE REF TO temp41.
      DATA lv_tabix LIKE sy-tabix.
      DATA lv_name TYPE string.
      DATA temp42 LIKE sy-subrc.
      DATA temp43 LIKE sy-tabix.
        DATA lv_suffix TYPE i.
          DATA temp44 LIKE sy-subrc.
          DATA temp45 LIKE sy-tabix.
      DATA temp46 TYPE abap_componentdescr.
    DATA struc TYPE REF TO cl_abap_structdescr.
    DATA temp47 TYPE REF TO cl_abap_datadescr.
    DATA data LIKE temp47.
    DATA o_table_desc TYPE REF TO cl_abap_tabledescr.
    DATA temp48 LIKE LINE OF lt_rows.
    DATA lr_rows LIKE REF TO temp48.
      FIELD-SYMBOLS <row> TYPE data.
      DATA lv_index TYPE i.
    lt_rows = csv_split_rows( csv_strip_bom( val ) ).
    " no row, no header to build a table from
    IF lt_rows IS INITIAL.
      RETURN.
    ENDIF.




    temp24 = sy-tabix.
    READ TABLE lt_rows INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lt_cols = <temp23>.
    " a header written with a separator behind the last column

    lv_last = lines( lt_cols ).


    IF lv_last > 1.
      temp40 = sy-tabix.
      READ TABLE lt_cols INDEX lv_last ASSIGNING <temp39>.
      sy-tabix = temp40.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lv_last > 1 AND <temp39> IS INITIAL.
      DELETE lt_cols INDEX lv_last.
    ENDIF.



    LOOP AT lt_cols REFERENCE INTO lr_col.

      lv_tabix = sy-tabix.


      lv_name = csv_get_column_name( val   = lr_col->*
                                           index = lv_tabix ).
      " a name the header carries twice - and the fallback name may be
      " taken too (`A;COL3;A`), which made the structure creation below
      " raise CX_SY_STRUCT_COMP_NAME out of the method


      temp43 = sy-tabix.
      READ TABLE lt_names WITH KEY table_line = lv_name TRANSPORTING NO FIELDS.
      temp42 = sy-subrc.
      sy-tabix = temp43.
      IF temp42 = 0.
        lv_name = |COL{ lv_tabix }|.
        " DO with an EXIT, not WHILE line_exists( ): the 7.02 downport
        " evaluates a WHILE condition with a table expression once, in
        " front of the loop, and the loop never ended

        lv_suffix = 1.
        DO.


          temp45 = sy-tabix.
          READ TABLE lt_names WITH KEY table_line = lv_name TRANSPORTING NO FIELDS.
          temp44 = sy-subrc.
          sy-tabix = temp45.
          IF NOT temp44 = 0.
            EXIT.
          ENDIF.
          lv_suffix = lv_suffix + 1.
          lv_name = |COL{ lv_tabix }_{ lv_suffix }|.
        ENDDO.
      ENDIF.
      INSERT lv_name INTO TABLE lt_names.

      " a string per column - a fixed length cut every longer value

      CLEAR temp46.
      temp46-name = lv_name.
      temp46-type = cl_abap_elemdescr=>get_string( ).
      INSERT temp46 INTO TABLE lt_comp.
    ENDLOOP.


    struc = cl_abap_structdescr=>create( lt_comp ).

    temp47 ?= struc.

    data = temp47.

    o_table_desc = cl_abap_tabledescr=>create( p_line_type  = data
                                                     p_table_kind = cl_abap_tabledescr=>tablekind_std
                                                     p_unique     = abap_false ).

    CREATE DATA result TYPE HANDLE o_table_desc.
    ASSIGN result->* TO <tab>.



    LOOP AT lt_rows REFERENCE INTO lr_rows FROM 2.

      CREATE DATA lr_row TYPE HANDLE struc.

      ASSIGN lr_row->* TO <row>.


      lv_index = 0.
      LOOP AT lr_rows->* REFERENCE INTO lr_col.
        lv_index = lv_index + 1.
        UNASSIGN <field>.
        ASSIGN COMPONENT lv_index OF STRUCTURE <row> TO <field>.
        IF <field> IS NOT ASSIGNED.
          EXIT.
        ENDIF.
        <field> = lr_col->*.
      ENDLOOP.

      INSERT <row> INTO TABLE <tab>.
    ENDLOOP.
  ENDMETHOD.

  METHOD json_parse.
        DATA temp1 TYPE REF TO z2ui5_cl_utk_ajs.
        DATA x TYPE REF TO cx_root.
    TRY.


        temp1 = z2ui5_cl_utk_ajs=>parse( val ).
        temp1->to_abap( EXPORTING iv_corresponding = abap_true
                                               IMPORTING ev_container     = data ).


      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.
  ENDMETHOD.

  METHOD json_stringify.
        DATA temp49 TYPE REF TO z2ui5_if_utk_ajs.
        DATA li_ajson LIKE temp49.
        DATA x TYPE REF TO cx_root.
    TRY.


        temp49 ?= z2ui5_cl_utk_ajs=>create_empty( ).

        li_ajson = temp49.
        result = li_ajson->set( iv_path = `/`
                                iv_val  = any )->stringify( ).


      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = x.
    ENDTRY.
  ENDMETHOD.

  METHOD rtti_check_class_exists.

    " cached per name - see gt_class_exists at the declaration
    DATA lv_name TYPE string.
    FIELD-SYMBOLS <ls_hit> TYPE z2ui5_cl_utk_util_context=>ty_s_class_exists.
        DATA lo_type TYPE REF TO cl_abap_typedescr.
          DATA temp1 TYPE xsdboolean.
    DATA temp50 TYPE z2ui5_cl_utk_util_context=>ty_s_class_exists.
    lv_name = to_upper( val ).


    READ TABLE gt_class_exists WITH KEY name = lv_name ASSIGNING <ls_hit>.
    IF sy-subrc = 0.
      result = <ls_hit>-exists.
      RETURN.
    ENDIF.

    TRY.
        " the cached spelling, not the caller's: the answer is stored under
        " the upper-case name, so the question has to be asked in it too -
        " otherwise the first caller's spelling decides every later answer
        " describe_by_name knows every type - a DDIC table, a structure, a
        " data element of that name is no class

        cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_name
                                             RECEIVING  p_descr_ref    = lo_type
                                             EXCEPTIONS type_not_found = 1 ).
        IF sy-subrc = 0 AND lo_type IS BOUND.

          temp1 = boolc( lo_type->kind = cl_abap_typedescr=>kind_class ).
          result = temp1.
        ENDIF.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.


    CLEAR temp50.
    temp50-name = lv_name.
    temp50-exists = result.
    INSERT temp50 INTO TABLE gt_class_exists.

  ENDMETHOD.

  METHOD rtti_check_ref_data.
        DATA lo_typdescr TYPE REF TO cl_abap_typedescr.
        DATA temp51 TYPE REF TO cl_abap_refdescr.
        DATA lo_referenced TYPE REF TO cl_abap_typedescr.
        DATA temp2 TYPE xsdboolean.

    TRY.
        " a kind comparison, not a CAST probe: the cast raised
        " CX_SY_MOVE_CAST_ERROR for every NON-reference value, and the
        " non-reference is the COMMON case on this path (every value routed
        " through conv_copy_ref_data asks) - deciding a type question by
        " exception is orders of magnitude more expensive than comparing.
        " cl_abap_refdescr covers data and object references alike, and so
        " does kind_ref

        lo_typdescr = cl_abap_typedescr=>describe_by_data( val ).
        IF lo_typdescr->kind <> cl_abap_typedescr=>kind_ref.
          RETURN.
        ENDIF.
        " kind_ref covers object references too, and the one caller that
        " dereferences on a true answer (conv_copy_ref_data: `from->*`)
        " cannot do that to an object reference. Only a reference to DATA
        " answers true

        temp51 ?= lo_typdescr.

        lo_referenced = temp51->get_referenced_type( ).

        temp2 = boolc( lo_referenced->kind <> cl_abap_typedescr=>kind_class AND lo_referenced->kind <> cl_abap_typedescr=>kind_intf ).
        result = temp2.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_classname_by_ref.

    " an unbound reference has no class - answer with an empty name instead
    " of letting the RTTI call fail. Callers ask this while rendering (error
    " context, response header), where a half-built object graph is normal
    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    result = substring_after( val = cl_abap_classdescr=>get_class_name( val )
                              sub = `\CLASS=` ).

  ENDMETHOD.

  METHOD rtti_get_type_kind.

    result = cl_abap_datadescr=>get_data_type_kind( val ).

  ENDMETHOD.

  METHOD rtti_get_type_name.
        DATA lo_descr TYPE REF TO cl_abap_typedescr.
        DATA temp52 TYPE REF TO cl_abap_elemdescr.
        DATA lo_ele LIKE temp52.
    TRY.


        lo_descr = cl_abap_elemdescr=>describe_by_data( val ).

        temp52 ?= lo_descr.

        lo_ele = temp52.
        result = lo_ele->get_relative_name( ).

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD rtti_get_t_attri_by_include.

    " `type` IS the include's descriptor - the component the caller took it
    " from (as_include = abap_true) carries the structure descriptor, and
    " RTTI descriptors are singletons. It used to be re-described by name,
    " an RTTI lookup per include on the binding path that could only hand
    " back the object already in hand - or fail for a local include type
    " whose absolute name does not resolve, where the direct cast cannot
    DATA sdescr TYPE REF TO cl_abap_structdescr.
        DATA lx_cast TYPE REF TO cx_sy_move_cast_error.
    TRY.
        sdescr ?= type.

      CATCH cx_sy_move_cast_error INTO lx_cast.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |Include type '{ type->absolute_name }' is not a structure|
            previous = lx_cast.
    ENDTRY.
    result = expand_components( val   = sdescr->get_components( )
                                depth = depth ).

  ENDMETHOD.

  METHOD expand_components.
    DATA temp53 LIKE LINE OF val.
    DATA lr_comp LIKE REF TO temp53.
        DATA lt_include TYPE abap_component_tab.
          DATA temp54 LIKE LINE OF lt_include.
          DATA lr_include LIKE REF TO temp54.

    " see the declaration: bounded so a cyclic include chain surfaces as a
    " readable error instead of a stack-overflow dump. 16 nested include
    " levels is far beyond any real DDIC structure
    IF depth > 16.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `RTTI_INCLUDE_RECURSION - include expansion exceeded 16 levels (cyclic include?)`.
    ENDIF.



    LOOP AT val REFERENCE INTO lr_comp.
      IF lr_comp->as_include = abap_true.
        " INCLUDE ... RENAMING WITH SUFFIX: the structure's components are
        " named <component><suffix>, and every nested level adds its own -
        " the bare include names do not exist on the structure, so a
        " binding path or ASSIGN COMPONENT built from them fails

        lt_include = rtti_get_t_attri_by_include( type  = lr_comp->type
                                                        depth = depth + 1 ).
        IF lr_comp->suffix IS NOT INITIAL.


          LOOP AT lt_include REFERENCE INTO lr_include.
            lr_include->name = lr_include->name && lr_comp->suffix.
          ENDLOOP.
        ENDIF.
        INSERT LINES OF lt_include INTO TABLE result.
      ELSE.
        INSERT lr_comp->* INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_oref.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    DATA temp55 TYPE REF TO cl_abap_classdescr.

    " describe_by_object_ref raises the classic exception REFERENCE_IS_INITIAL
    " for an initial reference - called functionally that is a runtime error no
    " CATCH reaches
    cl_abap_objectdescr=>describe_by_object_ref( EXPORTING  p_object_ref         = val
                                                 RECEIVING p_descr_ref           = lo_descr
                                                 EXCEPTIONS reference_is_initial = 1
                                                            OTHERS               = 2 ).
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `RTTI_REFERENCE_IS_INITIAL`.
    ENDIF.

    temp55 ?= lo_descr.
    result = temp55->attributes.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_any.

    DATA lo_struct        TYPE REF TO cl_abap_structdescr.
    DATA lo_type          TYPE REF TO cl_abap_typedescr.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_absolute_name TYPE string.
        DATA temp56 TYPE REF TO cl_abap_structdescr.
        DATA temp57 TYPE REF TO cl_abap_structdescr.
        DATA temp25 TYPE REF TO cl_abap_tabledescr.
    FIELD-SYMBOLS <ls_attri_cache> TYPE z2ui5_cl_utk_util_context=>ty_s_attri_cache.
      DATA temp58 TYPE z2ui5_cl_utk_util_context=>ty_s_attri_cache.

    " describe_by_data never fails for a data object, and the reference case
    " is the one branch. The fallback chain that used to sit here - a second
    " describe_by_data_ref, then describe_by_name( val ) - could rescue no
    " input: the first only re-raised what the branch above had raised, and
    " a data object is no type name
    lo_type = cl_abap_typedescr=>describe_by_data( val ).
    IF lo_type->kind = cl_abap_typedescr=>kind_ref.
      " REFERENCE_IS_INITIAL - see rtti_get_t_attri_by_oref
      cl_abap_typedescr=>describe_by_data_ref( EXPORTING  p_data_ref           = val
                                               RECEIVING p_descr_ref           = lo_type
                                               EXCEPTIONS reference_is_initial = 1
                                                          OTHERS               = 2 ).
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `RTTI_REFERENCE_IS_INITIAL`.
      ENDIF.
    ENDIF.

    CASE lo_type->kind.
      WHEN cl_abap_typedescr=>kind_struct.

        temp56 ?= lo_type.
        lo_struct = temp56.
      WHEN cl_abap_typedescr=>kind_table.


        temp25 ?= lo_type.
        temp57 ?= temp25->get_table_line_type( ).
        lo_struct = temp57.
      WHEN OTHERS.
        lo_struct ?= lo_type.
    ENDCASE.

    " descriptor instances are singletons per type, so the identity check
    " guards against absolute names reused by other (local/anonymous) types
    lv_absolute_name = lo_struct->absolute_name.

    READ TABLE mt_attri_cache WITH KEY absolute_name = lv_absolute_name ASSIGNING <ls_attri_cache>.
    IF <ls_attri_cache> IS ASSIGNED AND <ls_attri_cache>-o_struct = lo_struct.
      result = <ls_attri_cache>-t_attri.
      RETURN.
    ENDIF.

    result = expand_components( lo_struct->get_components( ) ).

    IF <ls_attri_cache> IS ASSIGNED.
      <ls_attri_cache>-o_struct = lo_struct.
      <ls_attri_cache>-t_attri  = result.
    ELSE.

      CLEAR temp58.
      temp58-absolute_name = lv_absolute_name.
      temp58-o_struct = lo_struct.
      temp58-t_attri = result.
      INSERT temp58 INTO TABLE mt_attri_cache.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_t_ddic_fixed_values.
        DATA temp59 TYPE string.
        DATA typedescr TYPE REF TO cl_abap_typedescr.
        DATA temp60 TYPE REF TO cl_abap_elemdescr.
        DATA elemdescr LIKE temp60.

    IF rollname IS INITIAL.
      RETURN.
    ENDIF.

    TRY.


        temp59 = rollname.

        cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = temp59
                                             RECEIVING  p_descr_ref    = typedescr
                                             EXCEPTIONS type_not_found = 1
                                                        OTHERS         = 2 ).
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.


        temp60 ?= typedescr.

        elemdescr = temp60.

        result = rtti_get_t_fixvalues( elemdescr = elemdescr
                                       langu     = langu ).

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD conv_exit.

    DATA lv_message TYPE string.
    DATA lx_error   TYPE REF TO cx_root.

    DATA temp61 TYPE string.
    DATA conex LIKE temp61.
    IF output = abap_true.
      temp61 = |CONVERSION_EXIT_{ convexit }_OUTPUT|.
    ELSE.
      temp61 = |CONVERSION_EXIT_{ convexit }_INPUT|.
    ENDIF.

    conex = temp61.

    TRY.
        " CUNIT reads the unit in a language; the others take no such parameter
        IF from IS SUPPLIED AND convexit = `CUNIT`.
          CALL FUNCTION conex
            EXPORTING
              input    = from
              language = sy-langu
            IMPORTING
              output   = value
            EXCEPTIONS
              " a plain MESSAGE TYPE E of the exit ends the request without it
              error_message = 98
              OTHERS        = 99.
        ELSEIF from IS SUPPLIED.
          CALL FUNCTION conex
            EXPORTING
              input  = from
            IMPORTING
              output = value
            EXCEPTIONS
              error_message = 98
              OTHERS        = 99.
        ELSEIF convexit = `CUNIT`.
          CALL FUNCTION conex
            EXPORTING
              input    = value
              language = sy-langu
            IMPORTING
              output   = value
            EXCEPTIONS
              error_message = 98
              OTHERS        = 99.
        ELSE.
          CALL FUNCTION conex
            EXPORTING
              input  = value
            IMPORTING
              output = value
            EXCEPTIONS
              error_message = 98
              OTHERS        = 99.
        ENDIF.

      CATCH cx_root INTO lx_error.
        " no such exit, or a parameter it does not accept
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_error.
    ENDTRY.

    IF sy-subrc <> 0.
      " the exit raised its exception with MESSAGE ... RAISING, or sent a
      " plain MESSAGE TYPE E (error_message) - both leave it in sy-msg*
      IF sy-msgid IS NOT INITIAL.
        MESSAGE ID sy-msgid TYPE `E` NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 INTO lv_message.
      ELSE.
        lv_message = |{ conex } failed|.
      ENDIF.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = lv_message.
    ENDIF.

  ENDMETHOD.

  METHOD time_get_timestamp.
    GET TIME STAMP FIELD result.
  ENDMETHOD.

  METHOD time_get_timestampl.
    GET TIME STAMP FIELD result.
  ENDMETHOD.

  METHOD url_param_get.

    DATA lt_params TYPE z2ui5_cl_utk_util_context=>ty_t_name_value.
    DATA lv_val TYPE string.
    DATA temp62 TYPE string.
    DATA temp63 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
    lt_params = url_param_get_tab( url ).

    lv_val = c_trim_lower( val ).

    CLEAR temp62.

    READ TABLE lt_params INTO temp63 WITH KEY n = lv_val.
    IF sy-subrc = 0.
      temp62 = temp63-v.
    ENDIF.
    result = temp62.

  ENDMETHOD.

  METHOD url_param_get_tab.

    " a full URL or a request URI carries a path before its query: cut at
    " the FIRST `?` only. A later `?` is a legal, unencoded character of a
    " value (`title=why?`) - cutting there dropped every parameter before
    " it, app_start included, and the shell fell back to the start page
    " declared, not inline: DATA( ) from a generic CLIKE parameter is
    " "fixed type STRING used for generic type CLIKE" in the extended check
    DATA lv_search TYPE string.
    DATA lv_startup TYPE string.
      DATA lv_before TYPE string.
      DATA lv_packed TYPE string.
      DATA lv_rest TYPE string.
    TYPES temp3 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_param TYPE temp3.
    DATA temp64 LIKE LINE OF lt_param.
    DATA lr_param LIKE REF TO temp64.
      DATA lv_name TYPE string.
      DATA lv_value TYPE string.
      DATA temp65 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
    lv_search = val.
    IF lv_search CS `?`.
      lv_search = substring_after( val = lv_search
                                   sub = `?` ).
    ENDIF.

    " The FLP packs the target's own parameters into ONE value,
    " sap-startup-params, with its `=` and `&` percent-encoded. Prepend &
    " before searching so it is also unwrapped when it is the first/only
    " query parameter (typical FLP target mapping). Only THAT value is
    " decoded: decoding the whole query first tore every legitimately
    " encoded `&` or `=` in any other value apart (`a=x%26y` became the
    " two parameters a=x and y=), and app_get_url wrote the damage back
    " into every generated link

    lv_startup = substring_after( val = |&{ lv_search }|
                                        sub = `&sap-startup-params=` ).
    IF lv_startup IS NOT INITIAL.
      " what stands BEFORE the wrapper is as much a parameter as what follows
      " it: `?app_start=x&sap-startup-params=...` used to lose app_start, and
      " a `sap-client` in front of the wrapper was gone from every link
      " app_get_url rebuilt from this table. lv_before keeps the prepended
      " `&`, so the empty first segment it produces below is skipped like a
      " trailing one

      lv_before = substring_before( val = |&{ lv_search }|
                                          sub = `&sap-startup-params=` ).


      SPLIT lv_startup AT `&` INTO lv_packed lv_rest.
      lv_packed = replace( val  = lv_packed
                           sub  = `%3D`
                           with = `=`
                           occ  = 0 ).
      " RFC 3986 allows lowercase hex digits in percent-encodings, so decode
      " %3d the same way as %3D (%26 contains no letters and needs no twin)
      lv_packed = replace( val  = lv_packed
                           sub  = `%3d`
                           with = `=`
                           occ  = 0 ).
      lv_packed = replace( val  = lv_packed
                           sub  = `%26`
                           with = `&`
                           occ  = 0 ).
      lv_search = lv_packed.
      IF lv_rest IS NOT INITIAL.
        lv_search = |{ lv_packed }&{ lv_rest }|.
      ENDIF.
      IF lv_before IS NOT INITIAL.
        lv_search = |{ lv_before }&{ lv_search }|.
      ENDIF.
    ENDIF.



    SPLIT lv_search AT `&` INTO TABLE lt_param.



    LOOP AT lt_param REFERENCE INTO lr_param.


      SPLIT lr_param->* AT `=` INTO lv_name lv_value.
      " an empty segment (empty search string, trailing &) would otherwise
      " produce a phantom nameless parameter that url_param_create_url
      " writes back out as a stray `=&`
      IF lv_name IS INITIAL.
        CONTINUE.
      ENDIF.
      " normalize the name so lookups are case-insensitive on every input
      " shape (with or without a leading path/question mark) - the value
      " keeps its original case

      CLEAR temp65.
      temp65-n = c_trim_lower( lv_name ).
      temp65-v = lv_value.
      INSERT temp65 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD xml_parse.
        DATA x TYPE REF TO cx_transformation_error.

    IF xml IS INITIAL.
      CLEAR any.
      RETURN.
    ENDIF.

    " a broken document, or one written for a type that has changed since,
    " raises a static transformation error - out of a method without RAISING
    " it reached the caller as CX_SY_NO_HANDLER, which no CATCH of this
    " repository's one exception class sees
    TRY.
        CALL TRANSFORMATION id
             SOURCE XML xml
             RESULT data = any.

      CATCH cx_transformation_error INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING val      = `XML_PARSE_ERROR - the XML does not fit the target`
                    previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD xml_srtti_parse.

    " the one combined document holds both elements, so it is the pair
    " parse with the same document on both sides - one copy of the
    " GET_RTTI / cast / CREATE DATA TYPE HANDLE sequence instead of two
    " that drift apart. Only a draft written before the split still comes
    " here (z2ui5_cl_ui5_srv_model=>attri_srtti_parse)
    result = xml_srtti_parse_pair( iv_type = rtti_data
                                   iv_data = rtti_data ).

  ENDMETHOD.

  METHOD xml_srtti_stringify.
      DATA srtti TYPE REF TO object.
      DATA lv_classname TYPE string.
          DATA lx_srtti TYPE REF TO cx_root.
          DATA lv_text TYPE string.

    IF rtti_check_class_exists( `ZCL_SRTTI_TYPEDESCR` ) = abap_true.



      lv_classname = `ZCL_SRTTI_TYPEDESCR`.
      CALL METHOD (lv_classname)=>(`CREATE_BY_DATA_OBJECT`)
        EXPORTING
          data_object = data
        RECEIVING
          srtti       = srtti.
      CALL TRANSFORMATION id SOURCE srtti = srtti dobj = data RESULT XML result.

    ELSE.

      TRY.
          CALL METHOD z2ui5_cl_utk_srt_type=>(`CREATE_BY_DATA_OBJECT`)
            EXPORTING
              data_object = data
            RECEIVING
              srtti       = srtti.
          CALL TRANSFORMATION id SOURCE srtti = srtti dobj = data RESULT XML result.


        CATCH cx_root INTO lx_srtti.

          " keep the root cause - a transformation error on the caller's own
          " data must not be masked behind a bare UNSUPPORTED_FEATURE

          lv_text = `UNSUPPORTED_FEATURE`.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val      = lv_text
              previous = lx_srtti.

      ENDTRY.
    ENDIF.

  ENDMETHOD.

  METHOD xml_stringify.

    CALL TRANSFORMATION id
         SOURCE data = any
         RESULT XML result
         OPTIONS data_refs = `heap-or-create`.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_table_name.

    DATA lo_obj    TYPE REF TO cl_abap_typedescr.
    DATA lo_struct TYPE REF TO cl_abap_structdescr.
            DATA temp66 TYPE REF TO cl_abap_structdescr.
            DATA temp67 TYPE REF TO cl_abap_structdescr.
            DATA temp26 TYPE REF TO cl_abap_tabledescr.

    IF table_name IS INITIAL.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `TABLE_NAME_INITIAL_ERROR`.
    ENDIF.

    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = table_name
                                         RECEIVING  p_descr_ref    = lo_obj
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      " an unknown name has no columns - the result stays empty, as it always
      " did (the former TABLE_NOT_FOUND raise sat inside its own CATCH cx_root)
      RETURN.
    ENDIF.

    " one describe: a structure (DDIC table, structure, view) or a table
    " type, whose line type is the structure. Anything else has no columns
    TRY.
        CASE lo_obj->kind.
          WHEN cl_abap_typedescr=>kind_struct.

            temp66 ?= lo_obj.
            lo_struct = temp66.
          WHEN cl_abap_typedescr=>kind_table.


            temp26 ?= lo_obj.
            temp67 ?= temp26->get_table_line_type( ).
            lo_struct = temp67.
          WHEN OTHERS.
            RETURN.
        ENDCASE.
      CATCH cx_sy_move_cast_error.
        RETURN.
    ENDTRY.

    " expand_components also applies the RENAMING WITH SUFFIX of an include
    result = expand_components( lo_struct->get_components( ) ).

  ENDMETHOD.

  METHOD itab_corresponding.

    FIELD-SYMBOLS <row_in>  TYPE any.
    FIELD-SYMBOLS <row_out> TYPE any.

    LOOP AT val ASSIGNING <row_in>.
      INSERT INITIAL LINE INTO TABLE tab ASSIGNING <row_out>.
      MOVE-CORRESPONDING <row_in> TO <row_out>.
    ENDLOOP.

  ENDMETHOD.

  METHOD itab_get_by_struc.

    DATA lt_attri TYPE abap_component_tab.
    DATA temp68 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp68.
      FIELD-SYMBOLS <component> TYPE any.
          DATA temp69 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
    lt_attri = rtti_get_t_attri_by_any( val ).


    LOOP AT lt_attri REFERENCE INTO lr_attri.


      ASSIGN COMPONENT lr_attri->name OF STRUCTURE val TO <component>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      CASE rtti_get_type_kind( <component> ).

        " skip components that cannot be moved into the string value: tables,
        " nested structures and references would raise an unhandled move
        " error at runtime
        WHEN cl_abap_typedescr=>typekind_table OR
             cl_abap_typedescr=>typekind_struct1 OR
             cl_abap_typedescr=>typekind_struct2 OR
             cl_abap_typedescr=>typekind_dref OR
             cl_abap_typedescr=>typekind_oref.

        WHEN OTHERS.
          " through data_get_string, not a plain MOVE: that writes the sign
          " BEHIND a number, so -5 read `5-` and a packed -12.50 `12.50-`

          CLEAR temp69.
          temp69-n = lr_attri->name.
          temp69-v = data_get_string( <component> ).
          INSERT temp69 INTO TABLE result.
      ENDCASE.

    ENDLOOP.

  ENDMETHOD.

  METHOD itab_filter_by_t_range.

    DATA ref TYPE REF TO data.
      DATA ls_filter LIKE LINE OF val.
        FIELD-SYMBOLS <field> TYPE any.

    LOOP AT tab REFERENCE INTO ref.

      LOOP AT val INTO ls_filter.

        IF ls_filter-t_range IS INITIAL.
          CONTINUE.
        ENDIF.


        ASSIGN ref->(ls_filter-name) TO <field>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        IF <field> NOT IN ls_filter-t_range.
          DELETE tab.
          EXIT.
        ENDIF.

      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD filter_get_sql_where.

    DATA ls_filter LIKE LINE OF val.
      DATA lv_include TYPE string.
      DATA lv_exclude TYPE string.
      DATA ls_range LIKE LINE OF ls_filter-t_range.
        DATA lv_cond TYPE string.
          DATA temp70 TYPE string.
          DATA temp71 TYPE string.
      DATA temp72 TYPE string.
      DATA lv_field_where LIKE temp72.
    LOOP AT val INTO ls_filter.

      IF ls_filter-t_range IS INITIAL.
        CONTINUE.
      ENDIF.

      " the select-options are bound to the view, so the name comes back from
      " the browser - only a plain field name goes into the WHERE clause, never
      " a condition or a subquery on another table
      " a character set instead of a regex: PCRE is not on 7.02, POSIX not
      " on ABAP Cloud
      IF ls_filter-name IS INITIAL
          OR ls_filter-name CN `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_/`.
        CONTINUE.
      ENDIF.

      " select-option semantics: a row matches one of the including ranges
      " and none of the excluding ones. An excluding range arrives here
      " already negated (filter_get_sql_cond_by_range), so the includes are
      " joined with OR and the excludes with AND - OR-ing them too let
      " every row through that missed a single exclude

      lv_include = ``.

      lv_exclude = ``.

      LOOP AT ls_filter-t_range INTO ls_range.

        lv_cond = filter_get_sql_cond_by_range( fieldname = ls_filter-name
                                                      range     = ls_range ).
        IF lv_cond IS INITIAL.
          CONTINUE.
        ENDIF.
        IF ls_range-sign = `E`.

          IF lv_exclude IS INITIAL.
            temp70 = lv_cond.
          ELSE.
            temp70 = |{ lv_exclude } AND { lv_cond }|.
          ENDIF.
          lv_exclude = temp70.
        ELSE.

          IF lv_include IS INITIAL.
            temp71 = lv_cond.
          ELSE.
            temp71 = |{ lv_include } OR { lv_cond }|.
          ENDIF.
          lv_include = temp71.
        ENDIF.
      ENDLOOP.


      IF lv_include IS NOT INITIAL AND lv_exclude IS NOT INITIAL.
        temp72 = |( { lv_include } ) AND { lv_exclude }|.
      ELSEIF lv_include IS NOT INITIAL.
        temp72 = lv_include.
      ELSE.
        temp72 = lv_exclude.
      ENDIF.

      lv_field_where = temp72.

      IF lv_field_where IS INITIAL.
        CONTINUE.
      ENDIF.

      IF result IS INITIAL.
        result = |( { lv_field_where } )|.
      ELSE.
        result = |{ result } AND ( { lv_field_where } )|.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD filter_get_sql_cond_by_range.

    DATA lv_low TYPE string.
    DATA lv_high TYPE string.
    DATA lv_option LIKE range-option.
    DATA lv_like TYPE string.
    DATA lv_pos TYPE i.
    DATA lv_len TYPE i.
      DATA lv_char TYPE string.
    lv_low = replace( val  = range-low
                            sub  = `'`
                            with = `''`
                            occ  = 0 ).

    lv_high = replace( val  = range-high
                             sub  = `'`
                             with = `''`
                             occ  = 0 ).

    lv_option = range-option.

    IF range-sign = `E`.
      lv_option = filter_option_negate( lv_option ).
    ENDIF.

    " CP: * and + are the wildcards and # makes the next character a plain
    " one (`#*` is a star), as in an IN range. A _ or % the user typed is a
    " plain character, so it is escaped for LIKE

    lv_like = ``.

    lv_pos = 0.

    lv_len = strlen( lv_low ).
    WHILE lv_pos < lv_len.

      lv_char = substring( val = lv_low
                                 off = lv_pos
                                 len = 1 ).
      IF lv_char = `#` AND lv_pos + 1 < lv_len.
        lv_pos = lv_pos + 1.
        lv_char = substring( val = lv_low
                             off = lv_pos
                             len = 1 ).
        IF lv_char CA `#%_`.
          lv_like = lv_like && `#` && lv_char.
        ELSE.
          lv_like = lv_like && lv_char.
        ENDIF.
      ELSEIF lv_char = `*`.
        lv_like = lv_like && `%`.
      ELSEIF lv_char = `+`.
        lv_like = lv_like && `_`.
      ELSEIF lv_char CA `#%_`.
        lv_like = lv_like && `#` && lv_char.
      ELSE.
        lv_like = lv_like && lv_char.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

    CASE lv_option.
      WHEN `EQ`.
        result = |{ fieldname } = '{ lv_low }'|.
      WHEN `NE`.
        result = |{ fieldname } <> '{ lv_low }'|.
      WHEN `LT`.
        result = |{ fieldname } < '{ lv_low }'|.
      WHEN `LE`.
        result = |{ fieldname } <= '{ lv_low }'|.
      WHEN `GT`.
        result = |{ fieldname } > '{ lv_low }'|.
      WHEN `GE`.
        result = |{ fieldname } >= '{ lv_low }'|.
      WHEN `CP`.
        result = |{ fieldname } LIKE '{ lv_like }' ESCAPE '#'|.
      WHEN `NP`.
        result = |{ fieldname } NOT LIKE '{ lv_like }' ESCAPE '#'|.
      WHEN `BT`.
        result = |{ fieldname } BETWEEN '{ lv_low }' AND '{ lv_high }'|.
      WHEN `NB`.
        result = |{ fieldname } NOT BETWEEN '{ lv_low }' AND '{ lv_high }'|.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_t.

    result = msg_get_internal( val ).
    IF result IS INITIAL AND val2 IS NOT INITIAL.
      result = msg_get_internal( val2 ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_clike.

    CASE rtti_get_type_kind( val ).
      " typekind_clike/_csequence are generic kinds of formal parameters and
      " can never be returned for a concrete data object - list the concrete
      " character-like kinds (c, string, n, d, t) instead
      WHEN cl_abap_datadescr=>typekind_char OR
          cl_abap_datadescr=>typekind_string OR
          cl_abap_datadescr=>typekind_num OR
          cl_abap_datadescr=>typekind_date OR
          cl_abap_datadescr=>typekind_time.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_check_printable.
    DATA lv_type_kind TYPE string.
    DATA temp3 TYPE xsdboolean.

    IF rtti_check_clike( val ) = abap_true.
      result = abap_true.
      RETURN.
    ENDIF.


    lv_type_kind = rtti_get_type_kind( val ).

    temp3 = boolc( lv_type_kind = cl_abap_datadescr=>typekind_hex OR rtti_check_typekind_number( lv_type_kind ) = abap_true ).
    result = temp3.

  ENDMETHOD.

  METHOD error_get_source_position.

    " typed like the EXPORTING parameters of get_source_position (syrepid is
    " CHAR40) - they are passed by reference, so a string would not be
    " type-compatible here
    DATA lv_program TYPE c LENGTH 40.
    DATA lv_include TYPE c LENGTH 40.
    DATA lv_line    TYPE i.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    " open-abap - the transpiled JS runtime behind the node tests - implements
    " get_source_position by reading a field that only the RAISE statement
    " writes, and fails with a JS TypeError for every other exception (a
    " runtime-thrown one, or one built with NEW). That error is not an ABAP
    " exception, so the TRY below cannot intercept it and the caller would go
    " down instead of reporting the error it was diagnosing. sy-saprl is
    " `OPEN` on that runtime and a real release everywhere else.
    IF sy_get( )-saprl = `OPEN`.
      RETURN.
    ENDIF.

    TRY.
        val->get_source_position( IMPORTING program_name = lv_program
                                            include_name = lv_include
                                            source_line  = lv_line ).
      CATCH cx_root ##NO_HANDLER.
        " never let the diagnostic be the reason a caller fails
    ENDTRY.

    IF lv_program IS INITIAL AND lv_line IS INITIAL.
      RETURN.
    ENDIF.

    result = c_trim( lv_program ).
    " the include is the interesting part for a class (...CM001 = the method
    " that raised); repeating it when it equals the program adds nothing
    IF lv_include IS NOT INITIAL AND lv_include <> lv_program.
      result = |{ result } / { c_trim( lv_include ) }|.
    ENDIF.
    IF lv_line IS NOT INITIAL.
      result = |{ result } / line { lv_line }|.
    ENDIF.

  ENDMETHOD.

  METHOD error_get_attributes.

    " declared, NOT `DATA(lv_name) = CONV string( lr_attri->name )`: a CONV
    " that is the whole right-hand side of an assignment is "Redundant
    " conversion for type STRING" in SLIN - the assignment converts by
    " itself. The variable stays a string on purpose: the RTTI name is a
    " CHAR field whose trailing blanks have no business in the rendered name
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.
        DATA lt_attri TYPE abap_attrdescr_tab.
    DATA temp73 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp73.
      DATA temp74 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    TRY.

        lt_attri = rtti_get_t_attri_by_oref( val ).
      CATCH cx_root.
        RETURN.
    ENDTRY.



    LOOP AT lt_attri REFERENCE INTO lr_attri "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false
           AND is_class    = abap_false.

      CASE lr_attri->name.
          " rendered by the caller (PREVIOUS as the next chain entry,
          " KERNEL_ERRID as its own line) or without information value
        WHEN `PREVIOUS` OR `TEXTID` OR `IS_RESUMABLE` OR `KERNEL_ERRID`.
          CONTINUE.
      ENDCASE.

      lv_name = lr_attri->name.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - see unassign_data for the
      " release behaviour (#1937). INSIDE A LOOP the stale-subrc reading is
      " not just "skipped one attribute": a failed ASSIGN leaves the symbol
      " on the PREVIOUS iteration's attribute, so a stale 0 renders that
      " value under this attribute's name - a wrong value in the error dump,
      " which is the one place a reader has nothing else to go by
      UNASSIGN <comp>.
      ASSIGN val->(lv_name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF rtti_check_printable( <comp> ) = abap_false OR <comp> IS INITIAL.
        CONTINUE.
      ENDIF.


      CLEAR temp74.
      temp74-n = lv_name.
      temp74-v = c_trim( |{ <comp> }| ).
      INSERT temp74 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD ui5_get_msg_type.

    " A (abort) and X (exit) are the two SAP message types above E - a
    " BAPIRET2 or SYMSG row of either is an error, never an information
    CASE val.
      WHEN `E` OR `A` OR `X`.
        result = cs_ui5_msg_type-e.
      WHEN `S`.
        result = cs_ui5_msg_type-s.
      WHEN `W`.
        result = cs_ui5_msg_type-w.
      WHEN OTHERS.
        result = cs_ui5_msg_type-i.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_create_tab_by_names.

    DATA lt_comp TYPE abap_component_tab.

    DATA lv_name LIKE LINE OF val.
      DATA temp75 TYPE abap_componentdescr.
    LOOP AT val INTO lv_name.
      " a string per column - a fixed length would cut every longer value

      CLEAR temp75.
      temp75-name = lv_name.
      temp75-type = cl_abap_elemdescr=>get_string( ).
      INSERT temp75 INTO TABLE lt_comp.
    ENDLOOP.
    result = rtti_create_tab_by_comps( lt_comp ).

  ENDMETHOD.

  METHOD rtti_create_tab_by_comps.

    DATA lo_struct TYPE REF TO cl_abap_structdescr.
    DATA lo_table  TYPE REF TO cl_abap_tabledescr.

    lo_struct = cl_abap_structdescr=>create( val ).
    lo_table = cl_abap_tabledescr=>create( p_line_type  = lo_struct
                                           p_table_kind = cl_abap_tabledescr=>tablekind_std ).
    CREATE DATA result TYPE HANDLE lo_table.

  ENDMETHOD.

  METHOD rtti_create_tab_by_name.

    " type_not_found is a classic exception: called functionally, an unknown
    " name ends in a short dump no CATCH stops - so it is handled here and
    " the caller gets an unbound reference instead
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA temp76 TYPE REF TO cl_abap_datadescr.
    DATA data_desc LIKE temp76.
    DATA gr_dyntable_typ TYPE REF TO cl_abap_tabledescr.
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = val
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    " a class or an interface of that name is no data type - the kind, not
    " IS INSTANCE OF, which the 7.02 downport cannot express
    IF lo_type->kind = cl_abap_typedescr=>kind_class OR lo_type->kind = cl_abap_typedescr=>kind_intf.
      RETURN.
    ENDIF.

    temp76 ?= lo_type.

    data_desc = temp76.

    gr_dyntable_typ = cl_abap_tabledescr=>create( data_desc ).
    CREATE DATA result TYPE HANDLE gr_dyntable_typ.

  ENDMETHOD.

  METHOD msg_get.

    DATA lt_msg TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
    DATA temp77 TYPE z2ui5_cl_utk_util_context=>ty_s_msg.
    DATA temp78 TYPE z2ui5_cl_utk_util_context=>ty_s_msg.
    lt_msg = msg_get_t( val  = val
                              val2 = val2 ).

    CLEAR temp77.

    READ TABLE lt_msg INTO temp78 INDEX 1.
    IF sy-subrc = 0.
      temp77 = temp78.
    ENDIF.
    result = temp77.

  ENDMETHOD.

  METHOD rtti_get_data_element_text_l.

    result = rtti_get_data_element_texts( val )-long.

  ENDMETHOD.

  METHOD rtti_get_ddic_type_name.

    DATA temp79 TYPE REF TO cl_abap_elemdescr.
    temp79 ?= type.
    result = substring_after( val = temp79->absolute_name
                              sub = `\TYPE=` ).

  ENDMETHOD.

  METHOD rtti_create_sel_tab_type.

    DATA lt_comp TYPE cl_abap_structdescr=>component_table.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.
    DATA lo_table TYPE REF TO cl_abap_tabledescr.
        DATA temp80 TYPE REF TO cl_abap_tabledescr.
        DATA lx_cast TYPE REF TO cx_root.
    DATA lo_line TYPE REF TO cl_abap_datadescr.
        DATA temp81 TYPE REF TO cl_abap_structdescr.
        DATA lo_struct LIKE temp81.
        DATA temp82 TYPE REF TO cl_abap_elemdescr.
        DATA lo_elem LIKE temp82.
        DATA temp83 TYPE abap_componentdescr.
    DATA temp84 LIKE sy-subrc.
      DATA lo_type_bool TYPE REF TO cl_abap_typedescr.
      DATA temp85 TYPE abap_componentdescr.
      DATA temp27 TYPE REF TO cl_abap_datadescr.
    DATA lo_line_type TYPE REF TO cl_abap_structdescr.

    " an unbound reference left <tab> unassigned and describe_by_data dumped
    " with GETWA_NOT_ASSIGNED; a reference to a scalar failed the cast below.
    " Both are the caller's mistake and answer as the framework's exception
    IF ir_tab IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `RTTI_CREATE_SEL_TAB_TYPE: no table reference supplied`.
    ENDIF.
    ASSIGN ir_tab->* TO <tab>.


    TRY.

        temp80 ?= cl_abap_typedescr=>describe_by_data( <tab> ).
        lo_table = temp80.

      CATCH cx_root INTO lx_cast.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = lx_cast.
    ENDTRY.

    " decide the line kind by RTTI instead of by a failing cast: the CATCH
    " branch cast to cl_abap_elemdescr sat outside any TRY, so a table whose
    " line is itself a table or a reference raised CX_SY_MOVE_CAST_ERROR

    lo_line = lo_table->get_table_line_type( ).
    CASE lo_line->kind.
      WHEN cv_typedescr_kind_struct.

        temp81 ?= lo_line.

        lo_struct = temp81.
        lt_comp = lo_struct->get_components( ).
      WHEN cv_typedescr_kind_elem.
        result-check_table_line = abap_true.

        temp82 ?= lo_line.

        lo_elem = temp82.

        CLEAR temp83.
        temp83-name = `TAB_LINE`.
        temp83-type = lo_elem.
        INSERT temp83 INTO TABLE lt_comp.
      WHEN OTHERS.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = `RTTI_CREATE_SEL_TAB_TYPE: a table of tables or references has no selectable line`.
    ENDCASE.


    READ TABLE lt_comp WITH KEY name = sel_field_name TRANSPORTING NO FIELDS.
    temp84 = sy-subrc.
    IF add_sel_field = abap_true
        AND NOT temp84 = 0. "#EC CI_SORTSEQ

      lo_type_bool = cl_abap_typedescr=>describe_by_name( `ABAP_BOOL` ).

      CLEAR temp85.
      temp85-name = sel_field_name.

      temp27 ?= lo_type_bool.
      temp85-type = temp27.
      INSERT temp85 INTO TABLE lt_comp.
    ENDIF.


    lo_line_type = cl_abap_structdescr=>create( lt_comp ).
    result-tabledescr = cl_abap_tabledescr=>create( lo_line_type ).

  ENDMETHOD.

  METHOD msg_get_by_msg.

    DATA temp86 TYPE ty_s_msg.
    DATA ls_msg LIKE temp86.
    CLEAR temp86.
    temp86-id = id.
    temp86-no = no.
    temp86-v1 = v1.
    temp86-v2 = v2.
    temp86-v3 = v3.
    temp86-v4 = v4.

    ls_msg = temp86.
    result = msg_get( ls_msg ).

  ENDMETHOD.

  METHOD c_ends_with.

    DATA temp87 TYPE string.
    DATA lv_val LIKE temp87.
    DATA temp88 TYPE string.
    DATA lv_suffix LIKE temp88.
    DATA lv_len_suffix TYPE i.
    DATA lv_len_val TYPE i.
    DATA lv_off TYPE i.
    DATA temp4 TYPE xsdboolean.
    temp87 = val.

    lv_val = temp87.

    temp88 = suffix.

    lv_suffix = temp88.

    lv_len_suffix = strlen( lv_suffix ).

    lv_len_val = strlen( lv_val ).

    IF lv_len_val < lv_len_suffix.
      result = abap_false.
      RETURN.
    ENDIF.


    lv_off = lv_len_val - lv_len_suffix.

    temp4 = boolc( lv_val+lv_off(lv_len_suffix) = lv_suffix ).
    result = temp4.

  ENDMETHOD.

  METHOD rtti_check_table.

    DATA temp5 TYPE xsdboolean.
    temp5 = boolc( rtti_get_type_kind( val ) = cl_abap_typedescr=>typekind_table ).
    result = temp5.

  ENDMETHOD.

  METHOD rtti_check_structure.
        DATA lo_type TYPE REF TO cl_abap_typedescr.
        DATA temp6 TYPE xsdboolean.

    TRY.

        lo_type = cl_abap_typedescr=>describe_by_data( val ).

        temp6 = boolc( lo_type->kind = cl_abap_typedescr=>kind_struct ).
        result = temp6.
      CATCH cx_root.
        result = abap_false.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_check_typekind_number.

    CASE val.
      WHEN cl_abap_typedescr=>typekind_int
          OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2
          OR cl_abap_typedescr=>typekind_packed
          OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34
          OR `8`.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD data_get_string.

    " the plain assignment is what turns an elementary value into its text
    " - the same trick get_comp_str( ) uses. A value the runtime refuses to
    " convert must not be the reason a box does not appear
    TRY.
        " a number through a string template: the assignment puts the sign
        " BEHIND it - -5 came out as `5-`, a packed -12.50 as `12.50-`
        IF rtti_check_typekind_number( rtti_get_type_kind( val ) ) = abap_true.
          result = |{ val }|.
        ELSE.
          result = val.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " a number reaches a character target right-aligned in the length its
    " type needs (` 12` for an i on some runtimes), and a CHAR field brings
    " its padding along - neither is what the value says
    result = c_trim( result ).

  ENDMETHOD.

  METHOD conv_string_to_number.

    DATA temp89 TYPE string.
    DATA lv_val TYPE string.
    DATA lv_dot_count TYPE i.
    DATA lv_comma_count TYPE i.
    DATA lv_decimal TYPE string.
    DATA lv_i TYPE i.
    DATA lv_len TYPE i.
    DATA lv_last TYPE i.
    DATA lv_clean TYPE string.
      DATA lv_c TYPE string.
    DATA lv_point_count TYPE i.
    temp89 = val.

    lv_val = c_trim( temp89 ).

    " Which separator is the decimal one:
    " - both a dot and a comma occur: the one that occurs LAST
    "   (`1.234,56` and `1,234.56` are both 1234.56)
    " - only one kind, more than once: thousands separators, no decimals
    "   (`1.234.567`, `1,000,000`)
    " - only one kind, once: the decimal separator (`3,14`, `3.14`). So
    "   `1,000` is 1 (European convention) - a single separator cannot be
    "   told apart from a thousands separator, the decimal reading wins
    " Every other separator is a thousands separator and is skipped.




    lv_i = 0.

    lv_len = strlen( lv_val ).

    lv_last = lv_len - 1.
    WHILE lv_i < lv_len.
      CASE lv_val+lv_i(1).
        WHEN `.`.
          lv_dot_count = lv_dot_count + 1.
          lv_decimal = `.`.
        WHEN `,`.
          lv_comma_count = lv_comma_count + 1.
          lv_decimal = `,`.
      ENDCASE.
      lv_i = lv_i + 1.
    ENDWHILE.
    " lv_decimal holds the last separator - right when both kinds occur
    IF ( lv_dot_count = 0 OR lv_comma_count = 0 ) AND ( lv_dot_count > 1 OR lv_comma_count > 1 ).
      CLEAR lv_decimal.
    ENDIF.

    " Normalize: keep only digits, minus, and the decimal separator as `.`

    lv_clean = ``.
    lv_i = 0.
    WHILE lv_i < lv_len.

      lv_c = lv_val+lv_i(1).
      IF lv_c >= `0` AND lv_c <= `9`.
        lv_clean = lv_clean && lv_c.
      ELSEIF lv_c = `-` AND lv_i = 0.
        lv_clean = lv_clean && lv_c.
      ELSEIF lv_c = `-` AND lv_i = lv_last AND lv_val(1) <> `-`.
        " the sign behind the number, as a MOVE and WRITE put it
        lv_clean = `-` && lv_clean.
      ELSEIF lv_c = lv_decimal.
        lv_clean = lv_clean && `.`.
      ENDIF.
      " any other separator is a thousands separator - skipped
      lv_i = lv_i + 1.
    ENDWHILE.

    " Validate the normalized value explicitly: it needs at least one
    " digit and at most one decimal point (`1,234.5.6` keeps two). Return 0
    " for invalid input - the JS transpiler converts such strings leniently
    " instead of raising

    lv_point_count = count( val = lv_clean
                                  sub = `.` ).
    IF lv_point_count > 1 OR lv_clean NA `0123456789`.
      result = 0.
      RETURN.
    ENDIF.

    TRY.
        result = lv_clean.
      CATCH cx_root.
        result = 0.
    ENDTRY.

  ENDMETHOD.

  METHOD check_abap_cloud.

    IF gv_check_cloud_cached = abap_true.
      result = gv_check_cloud.
      RETURN.
    ENDIF.

    TRY.
        cl_abap_typedescr=>describe_by_name( `T100` ).
        gv_check_cloud = abap_false.
      CATCH cx_root.
        gv_check_cloud = abap_true.
    ENDTRY.
    gv_check_cloud_cached = abap_true.
    result = gv_check_cloud.

  ENDMETHOD.

  METHOD sy_get.

    result-datum = sy-datum.
    result-uzeit = sy-uzeit.
    result-uname = sy-uname.
    result-sysid = sy-sysid.
    result-saprl = sy-saprl.

  ENDMETHOD.

  METHOD rtti_get_t_fixvalues.

    TYPES:
      BEGIN OF fixvalue,
        low        TYPE c LENGTH 10,
        high       TYPE c LENGTH 10,
        option     TYPE c LENGTH 2,
        ddlanguage TYPE c LENGTH 1,
        ddtext     TYPE c LENGTH 60,
      END OF fixvalue.
    TYPES fixvalues TYPE STANDARD TABLE OF fixvalue WITH DEFAULT KEY.
    DATA lt_values TYPE fixvalues.

    DATA lv_langu  TYPE c LENGTH 1.
    DATA temp1     LIKE LINE OF lt_values.
    DATA lr_fix    LIKE REF TO temp1.
    DATA temp2     TYPE ty_s_fix_val.

    lv_langu = ` `.
    lv_langu = langu.

    CALL METHOD elemdescr->(`GET_DDIC_FIXED_VALUES`)
      EXPORTING
        p_langu        = lv_langu
      RECEIVING
        p_fixed_values = lt_values
      EXCEPTIONS
        not_found      = 1
        no_ddic_type   = 2
        OTHERS         = 3.

    LOOP AT lt_values REFERENCE INTO lr_fix.

      CLEAR temp2.
      temp2-low   = lr_fix->low.
      temp2-high  = lr_fix->high.
      temp2-descr = lr_fix->ddtext.
      INSERT temp2
             INTO TABLE result.

    ENDLOOP.

  ENDMETHOD.

  METHOD conv_decode_x_base64.
    DATA lv_web_http_name TYPE c LENGTH 19.
    DATA classname        TYPE c LENGTH 15.
    DATA lx_first         TYPE REF TO cx_root.

    TRY.

        lv_web_http_name = `CL_WEB_HTTP_UTILITY`.
        CALL METHOD (lv_web_http_name)=>(`DECODE_X_BASE64`)
          EXPORTING
            encoded = val
          RECEIVING
            decoded = result.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " the cause is chained below if the classic API fails too - the
        " two-TRY shape of conv_get_string_by_xstring, reasoning there
    ENDTRY.

    TRY.

        classname = `CL_HTTP_UTILITY`.
        CALL METHOD (classname)=>(`DECODE_X_BASE64`)
          EXPORTING
            encoded = val
          RECEIVING
            decoded = result.

      CATCH cx_root.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `UNSUPPORTED_BASE64_API - neither CL_WEB_HTTP_UTILITY nor CL_HTTP_UTILITY could decode here`
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD conv_encode_x_base64.
    DATA lv_web_http_name TYPE c LENGTH 19.
    DATA classname        TYPE c LENGTH 15.
    DATA lx_first         TYPE REF TO cx_root.

    TRY.

        lv_web_http_name = `CL_WEB_HTTP_UTILITY`.
        CALL METHOD (lv_web_http_name)=>(`ENCODE_X_BASE64`)
          EXPORTING
            unencoded = val
          RECEIVING
            encoded   = result.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " see conv_decode_x_base64
    ENDTRY.

    TRY.

        classname = `CL_HTTP_UTILITY`.
        CALL METHOD (classname)=>(`ENCODE_X_BASE64`)
          EXPORTING
            unencoded = val
          RECEIVING
            encoded   = result.

      CATCH cx_root.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `UNSUPPORTED_BASE64_API - neither CL_WEB_HTTP_UTILITY nor CL_HTTP_UTILITY could encode here`
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD conv_get_string_by_xstring.

    DATA lv_invalid TYPE abap_bool.

    " UTF-8 through the code-page method: one implementation of the two
    " conversion APIs and their fallback, not two
    conv_get_string_by_xstring_cp( EXPORTING val      = val
                                             codepage = `UTF-8`
                                             encoding = `UTF-8`
                                   IMPORTING result   = result
                                             invalid  = lv_invalid ).
    IF lv_invalid = abap_true.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `INVALID_UTF8 - the bytes are no valid UTF-8`.
    ENDIF.

  ENDMETHOD.

  METHOD conv_get_xstring_by_string.

    DATA conv           TYPE REF TO object.
    DATA conv_codepage  TYPE c LENGTH 21.
    DATA conv_out_class TYPE c LENGTH 19.
    DATA lx_first       TYPE REF TO cx_root.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_out
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_OUT~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate, same as conv_get_string_by_xstring: the capture is the
        " handling, the fall-through is the point
    ENDTRY.

    " Guarded for the same reason as its counterpart above: an unguarded
    " fallback let a raw dynamic-call exception out of a utility method.
    TRY.

        conv_out_class = `CL_ABAP_CONV_OUT_CE`.
        CALL METHOD (conv_out_class)=>create
          EXPORTING
            encoding = `UTF-8`
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            data   = val
          IMPORTING
            buffer = result.

      CATCH cx_root.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_OUT_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_classes_impl_intf.

    IF check_abap_cloud( ) IS NOT INITIAL.
      result = rtti_get_classes_intf_cloud( val              = val
                                            read_description = read_description ).
    ELSE.
      result = rtti_get_classes_intf_std( val              = val
                                          read_description = read_description ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_classes_intf_cloud.

    DATA obj TYPE REF TO object.
    FIELD-SYMBOLS <any> TYPE any.
    DATA lt_implementation_names TYPE string_table.
    DATA BEGIN OF ls_clskey.
    DATA clsname TYPE c LENGTH 30.
    DATA END OF ls_clskey.
    DATA xco_cp_abap         TYPE c LENGTH 11.
    DATA implementation_name LIKE LINE OF lt_implementation_names.
    DATA ls_class            LIKE LINE OF result.

    ls_clskey-clsname = val.

    xco_cp_abap = `XCO_CP_ABAP`.
    CALL METHOD (xco_cp_abap)=>interface
      EXPORTING
        iv_name      = ls_clskey-clsname
      RECEIVING
        ro_interface = obj.

    " an XCO object without the attribute knows no implementations: the
    " answer is the empty list the on-prem twin gives for an interface
    " nobody implements - not a kernel exception raised by hand
    " UNASSIGN + IS ASSIGNED, not sy-subrc - see unassign_data (#1937). The
    " SECOND hop is the one that bites: the symbol still holds the first
    " attribute when its ASSIGN fails, so a stale 0 would hand the WRONG
    " object to the GET_NAMES call below - and the caller reads the empty or
    " failed answer as "no user exit configured anywhere", the #2564 damage
    " picture, with nothing to point at
    UNASSIGN <any>.
    ASSIGN obj->(`IF_XCO_AO_INTERFACE~IMPLEMENTATIONS`) TO <any>.
    IF <any> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    obj = <any>.

    UNASSIGN <any>.
    ASSIGN obj->(`IF_XCO_INTF_IMPLEMENTATIONS_FC~ALL`) TO <any>.
    IF <any> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    obj = <any>.

    CALL METHOD obj->(`IF_XCO_INTF_IMPLEMENTATIONS~GET_NAMES`)
      RECEIVING
        rt_names = lt_implementation_names.

    LOOP AT lt_implementation_names INTO implementation_name.

      CLEAR ls_class.
      ls_class-classname = implementation_name.
      IF read_description = abap_true.
        " a class the XCO layer cannot describe (deleted mid-list, locked)
        " keeps its slot with a blank description - one broken implementer
        " must not hide every other one from the caller
        TRY.
            ls_class-description = rtti_get_class_descr_on_cloud( implementation_name ).
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
      INSERT ls_class INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_classes_intf_std.

    TYPES BEGIN OF ty_s_impl.
    TYPES clsname    TYPE c LENGTH 30.
    TYPES refclsname TYPE c LENGTH 30.
    TYPES END OF ty_s_impl.
    " DEFAULT KEY on purpose: this table is passed to the classic function
    " module SEO_INTERFACE_IMPLEM_GET_ALL (impkeys), whose formal parameter is
    " a STANDARD TABLE WITH DEFAULT KEY. WITH EMPTY KEY makes the table type
    " incompatible, so the CALL FUNCTION fails and no implementers are returned
    " (silently breaking user-exit discovery). Never change this key type.
    TYPES temp4 TYPE STANDARD TABLE OF ty_s_impl WITH DEFAULT KEY.
DATA lt_impl TYPE temp4.
    "#EC DEFAULT_KEY
    TYPES BEGIN OF ty_s_key.
    TYPES intkey TYPE c LENGTH 30.
    TYPES END OF ty_s_key.
    DATA ls_key TYPE ty_s_key.
    DATA BEGIN OF ls_clskey.
    DATA clsname TYPE c LENGTH 30.
    DATA END OF ls_clskey.
    DATA class    TYPE REF TO data.
    DATA type     TYPE c LENGTH 12.
    FIELD-SYMBOLS <class> TYPE data.
    DATA lr_impl  TYPE REF TO ty_s_impl.
    FIELD-SYMBOLS <description> TYPE any.
    DATA ls_class TYPE ty_s_class_descr.
    DATA lv_fm    TYPE string.

    ls_key-intkey = val.

    lv_fm = `SEO_INTERFACE_IMPLEM_GET_ALL`.
    CALL FUNCTION lv_fm
      EXPORTING
        intkey        = ls_key
      IMPORTING
        impkeys       = lt_impl
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    LOOP AT lt_impl REFERENCE INTO lr_impl.

      CLEAR ls_class.
      ls_class-classname = lr_impl->clsname.

      IF read_description = abap_true.

        " the repository structure only when a description is asked for -
        " the user-exit lookup (get_user_exit_class) never asks, and in a
        " stateless ICF session it runs once per request, so the dynamic
        " CREATE DATA of SEOC_CLASS_R was paid on every request for nothing
        IF class IS NOT BOUND.
          type = `SEOC_CLASS_R`.
          CREATE DATA class TYPE (type).
          ASSIGN class->* TO <class>.
        ENDIF.

        CLEAR <class>.
        ls_clskey-clsname = lr_impl->clsname.

        lv_fm = `SEO_CLASS_READ`.
        CALL FUNCTION lv_fm
          EXPORTING
            clskey        = ls_clskey
          IMPORTING
            class         = <class>
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
        " a class the repository cannot read (deleted mid-list, inactive,
        " locked) keeps its slot with a blank description. This used to
        " RAISE, which turned ONE broken implementer into an empty result
        " for the caller - and the framework caller swallows that into
        " "no user exit configured anywhere", the #2564 damage picture,
        " with no error to point at
        IF sy-subrc = 0.
          ASSIGN
            COMPONENT `DESCRIPT`
            OF STRUCTURE <class>
            TO <description>.
          " ...and the same for a structure that does not carry the
          " component: skipped, blank description, not an ASSERT. An
          " ASSERTION_FAILED is a short dump no TRY can take (the reasoning
          " is written out at z2ui5_cl_ui5_view_builder=>a), so it would
          " bypass the single top-level catch in
          " z2ui5_cl_ui5_http_handler=>_main and answer the request with
          " nothing at all - to report that one description is missing.
          " sy-subrc is the right check HERE: ASSIGN COMPONENT sets it to
          " tell "component not found" from "assigned", which is the one
          " ASSIGN shape the #1937 rule does not cover (see unassign_data)
          IF sy-subrc = 0.
            ls_class-description = <description>.
          ENDIF.
        ENDIF.

      ENDIF.

      INSERT
        ls_class
        INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_data_element_texts.

    DATA data_element_name TYPE string.
    DATA lv_do_fallback    TYPE abap_bool.

    data_element_name = val.

    TRY.
        rtti_get_dtel_texts_by_ddic( EXPORTING name        = data_element_name
                                     IMPORTING texts       = result
                                               do_fallback = lv_do_fallback ).
      CATCH cx_root.
        rtti_get_dtel_texts_by_xco( EXPORTING name        = data_element_name
                                    IMPORTING texts       = result
                                              do_fallback = lv_do_fallback ).
    ENDTRY.

    IF lv_do_fallback = abap_true AND result IS INITIAL.
      result-header = val.
      result-long = val.
      result-medium = val.
      result-short = val.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_dtel_texts_by_ddic.

    DATA ddic_ref TYPE REF TO data.
    DATA: BEGIN OF ddic,
            reptext   TYPE string,
            scrtext_s TYPE string,
            scrtext_m TYPE string,
            scrtext_l TYPE string,
          END OF ddic.
    DATA struct_descr TYPE REF TO cl_abap_structdescr.
    FIELD-SYMBOLS <ddic> TYPE data.
    DATA lo_typedescr TYPE REF TO cl_abap_typedescr.

    CLEAR texts.
    do_fallback = abap_false.

    cl_abap_typedescr=>describe_by_name( `T100` ).

    struct_descr ?= cl_abap_structdescr=>describe_by_name( `DFIES` ).

    CREATE DATA ddic_ref TYPE HANDLE struct_descr.

    " IS ASSIGNED, not sy-subrc, and a RETURN rather than an ASSERT: the
    " symbol is the unassign_data shape (#1937), and an ASSERTION_FAILED
    " here is a short dump the caller's own TRY cannot take - so the XCO
    " fallback it exists for would never run. The two branches below answer
    " a failure the same way
    ASSIGN ddic_ref->* TO <ddic>.
    IF <ddic> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    cl_abap_elemdescr=>describe_by_name( EXPORTING  p_name     = name
                                         RECEIVING p_descr_ref = lo_typedescr
                                         EXCEPTIONS OTHERS     = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CALL METHOD lo_typedescr->(`GET_DDIC_FIELD`)
      RECEIVING
        p_flddescr   = <ddic>
      EXCEPTIONS
        not_found    = 1
        no_ddic_type = 2
        OTHERS       = 3.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    MOVE-CORRESPONDING <ddic> TO ddic.
    texts-header = ddic-reptext.
    texts-short  = ddic-scrtext_s.
    texts-medium = ddic-scrtext_m.
    texts-long   = ddic-scrtext_l.
    do_fallback  = abap_true.

  ENDMETHOD.

  METHOD rtti_get_dtel_texts_by_xco.

    DATA data_element TYPE REF TO object.
    DATA content      TYPE REF TO object.
    DATA exists       TYPE abap_bool.
    DATA lv_xco_cp_abap_dictionary TYPE string.
    " A dynamic call checks its actual parameters against the formal ones at
    " runtime and converts nothing, so both sides are typed exactly as XCO
    " declares them. The name is sxco_ad_object_name (CHAR30), passed by
    " reference - a string there raised CX_SY_DYN_CALL_ILLEGAL_TYPE. Each
    " label is if_xco_dtel_content=>ts_field_label, a text (CHAR60) and its
    " length (NUMC2) - received into a string, every one raised the same.
    " Both ended in the CATCH below, so on ABAP Cloud every data element came
    " back with empty texts (or its own name, as the caller's fallback). The
    " shapes are written out because the XCO types exist on cloud only
    DATA lv_name TYPE c LENGTH 30.
    DATA: BEGIN OF ls_label,
            text   TYPE c LENGTH 60,
            length TYPE n LENGTH 2,
          END OF ls_label.

    CLEAR texts.
    do_fallback = abap_false.

    TRY.
        lv_name = name.
        lv_xco_cp_abap_dictionary = `XCO_CP_ABAP_DICTIONARY`.
        CALL METHOD (lv_xco_cp_abap_dictionary)=>(`DATA_ELEMENT`)
          EXPORTING
            iv_name         = lv_name
          RECEIVING
            ro_data_element = data_element.

        CALL METHOD data_element->(`IF_XCO_AD_DATA_ELEMENT~EXISTS`)
          RECEIVING
            rv_exists = exists.

        IF exists = abap_false.
          RETURN.
        ENDIF.

        CALL METHOD data_element->(`IF_XCO_AD_DATA_ELEMENT~CONTENT`)
          RECEIVING
            ro_content = content.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_HEADING_FIELD_LABEL`)
          RECEIVING
            rs_heading_field_label = ls_label.
        texts-header = ls_label-text.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_SHORT_FIELD_LABEL`)
          RECEIVING
            rs_short_field_label = ls_label.
        texts-short = ls_label-text.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_MEDIUM_FIELD_LABEL`)
          RECEIVING
            rs_medium_field_label = ls_label.
        texts-medium = ls_label-text.

        CALL METHOD content->(`IF_XCO_DTEL_CONTENT~GET_LONG_FIELD_LABEL`)
          RECEIVING
            rs_long_field_label = ls_label.
        texts-long = ls_label-text.

        do_fallback = abap_true.

      CATCH cx_root.
        do_fallback = abap_true.
    ENDTRY.

  ENDMETHOD.

  METHOD uuid_get_c32.
    DATA lv_uuid      TYPE c LENGTH 32.
    DATA lv_classname TYPE string.
    DATA lv_fm        TYPE string.
        DATA lx_uuid TYPE REF TO cx_root.

    TRY.

        TRY.

            lv_classname = `CL_SYSTEM_UUID`.
            CALL METHOD (lv_classname)=>if_system_uuid_static~create_uuid_c32
              RECEIVING
                uuid = lv_uuid.

          CATCH cx_root.

            lv_fm = `GUID_CREATE`.
            " error_message: a message the module sends would otherwise end
            " the request, which no CATCH reaches
            CALL FUNCTION lv_fm
              IMPORTING
                ev_guid_32    = lv_uuid
              EXCEPTIONS
                error_message = 1
                OTHERS        = 2.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
                EXPORTING
                  val = `GUID_CREATE_FAILED`.
            ENDIF.

        ENDTRY.

        result = lv_uuid.


      CATCH cx_root INTO lx_uuid.
        " both UUID mechanisms failed - raise the framework exception so the
        " consumer's single top-level catch can turn it into a handled error.
        " ASSERT would raise the uncatchable ASSERTION_FAILED and bypass that
        " catch (short dump instead of a handled error response).
        " z2ui5_cx_utk_util_error reads a uuid when it renders its full report,
        " so a renderer running while the raise below is on its way would
        " re-enter this method. gv_uuid_failed makes that nested call return an
        " empty UUID instead of raising again.
        IF gv_uuid_failed = abap_true.
          RETURN.
        ENDIF.
        gv_uuid_failed = abap_true.
        TRY.
            RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
              EXPORTING
                val = lx_uuid.
          CLEANUP.
            CLEAR gv_uuid_failed.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.

  METHOD rtti_get_class_descr_on_cloud.
        DATA obj TYPE REF TO object.
        DATA content TYPE REF TO object.
        DATA lv_classname TYPE c LENGTH 30.
        DATA xco_cp_abap TYPE c LENGTH 11.
        DATA lv_description TYPE c LENGTH 60.
    TRY.







        lv_classname = classname.

        xco_cp_abap = `XCO_CP_ABAP`.
        CALL METHOD (xco_cp_abap)=>(`CLASS`)
          EXPORTING
            iv_name  = lv_classname
          RECEIVING
            ro_class = obj.

        CALL METHOD obj->(`IF_XCO_AO_CLASS~CONTENT`)
          RECEIVING
            ro_content = content.

        " sxco_ar_short_description, CHAR60 - typed exactly, for the same
        " reason as the labels in rtti_get_dtel_texts_by_xco
        CALL METHOD content->(`IF_XCO_CLAS_CONTENT~GET_SHORT_DESCRIPTION`)
          RECEIVING
            rv_short_description = lv_description.
        result = lv_description.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD msg_get_internal.
        FIELD-SYMBOLS <tab> TYPE ANY TABLE.
        DATA lt_attri TYPE abap_component_tab.
        DATA temp90 TYPE ty_s_msg.
        DATA ls_result LIKE temp90.
        DATA temp91 LIKE LINE OF lt_attri.
        DATA ls_attri LIKE REF TO temp91.
          FIELD-SYMBOLS <comp> TYPE any.
          DATA temp92 TYPE z2ui5_cl_utk_util_context=>ty_s_msg.

    CASE rtti_get_type_kind( val ).

      WHEN cl_abap_datadescr=>typekind_table.

        " guarded like data_render_tab and data_get_headline - handing an
        " UNASSIGNED symbol to the method below is a GETWA_NOT_ASSIGNED
        " dump. No messages then, which is what "nothing in here is a
        " message" means to the caller: it falls back to the data renderer
        ASSIGN val TO <tab>.
        IF <tab> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        result = msg_get_internal_tab( <tab> ).

      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.

        IF val IS INITIAL.
          RETURN.
        ENDIF.

        IF iv_check_rap = abap_true AND check_is_rap_struct( val ) = abap_true.
          result = msg_get_rap( val ).
          RETURN.
        ENDIF.


        lt_attri = rtti_get_t_attri_by_any( val ).


        CLEAR temp90.

        ls_result = temp90.


        LOOP AT lt_attri REFERENCE INTO ls_attri.

          ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <comp>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          " only an ITEM that can HOLD messages is the envelope's payload -
          " a table, a structure or an object (the BALI item). A plain
          " ITEM field (a position number) became the whole message and
          " dropped the structure's other fields
          IF ls_attri->name = `ITEM` AND check_msg_container( <comp> ) = abap_true.
            result = msg_get_internal( <comp> ).
            RETURN.
          ENDIF.
          ls_result = msg_map( name = ls_attri->name
                               val  = <comp>
                               msg  = ls_result ).

        ENDLOOP.
        " a T100 message is a class AND a number. A component called ID
        " alone is the key column of any business row - built into a
        " message, it gave `I:0001:` (a missing class still answers a text)
        " and the data never reached the data renderer it was meant for
        IF ls_result-text IS INITIAL AND ls_result-id IS NOT INITIAL AND ls_result-no IS NOT INITIAL.
          ls_result-id = to_upper( ls_result-id ).
          MESSAGE ID ls_result-id TYPE `I` NUMBER ls_result-no
                  WITH ls_result-v1 ls_result-v2 ls_result-v3 ls_result-v4
                  INTO ls_result-text.
        ENDIF.
        INSERT ls_result INTO TABLE result.

      WHEN cl_abap_datadescr=>typekind_oref.
        " an unbound reference carries no message - guarded like the struct
        " and table branches guard theirs. Unguarded it fell through the
        " three handlers of msg_get_by_oref into a describe on the null
        " reference, and message_box_display( unbound ) ended in a 500
        " instead of the documented silence
        IF val IS NOT INITIAL.
          result = msg_get_by_oref( val ).
        ENDIF.

      WHEN OTHERS.

        " skip an empty character value like the struct branch does -
        " otherwise msg_get_t's val2 fallback can never take over and the
        " caller renders a message box with blank text
        IF rtti_check_clike( val ) IS NOT INITIAL AND val IS NOT INITIAL.

          CLEAR temp92.
          temp92-text = val.
          INSERT temp92 INTO TABLE result.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_by_oref.
        DATA temp93 TYPE REF TO cx_root.
        DATA lx LIKE temp93.
        DATA temp94 TYPE z2ui5_cl_utk_util_context=>ty_s_msg.
    DATA obj TYPE REF TO object.
    DATA lr_tab TYPE REF TO data.
    FIELD-SYMBOLS <tab> TYPE any.
    DATA temp95 TYPE z2ui5_cl_utk_util_context=>ty_s_msg.

    " four shapes, tried in turn and each on its own level - the nested
    " TRY/CATCH pyramid this used to be carried the attribute mapping twice,
    " three CATCH blocks deep, one fix away from drifting. Every attempt
    " that fails falls through to the next; the last one cannot fail
    " quietly, it maps whatever public attributes the object has

    " 1. an exception: its text, and its public attributes over it
    TRY.

        temp93 ?= val.

        lx = temp93.

        CLEAR temp94.
        temp94-type = `E`.
        temp94-text = lx->get_text( ).
        INSERT msg_get_by_oref_attri( io_obj = lx
                                      is_msg = temp94 ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.


    obj = val.



    " 2. an application log (IF_BALI_LOG)
    TRY.
        CREATE DATA lr_tab TYPE (`if_bali_log=>ty_item_table`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`IF_BALI_LOG~GET_ALL_ITEMS`)
          RECEIVING
            item_table = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 3. a logger (ZIF_LOGGER)
    TRY.
        CREATE DATA lr_tab TYPE (`BAPIRETTAB`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`ZIF_LOGGER~EXPORT_TO_TABLE`)
          RECEIVING
            rt_bapiret = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 4. any object: whatever public attributes carry a message part

    CLEAR temp95.
    INSERT msg_get_by_oref_attri( io_obj = obj
                                  is_msg = temp95 ) INTO TABLE result.

  ENDMETHOD.

  METHOD msg_map.

    result = msg.

    " The value is a component of an ARBITRARY structure: msg_get_internal
    " walks whatever an app hands to message_box_display( ) and maps every
    " component BY NAME. A business structure with a component that happens
    " to be called TEXT, ID, TYPE or V1 and is a TABLE, a nested structure
    " or a reference is not a message part - and the assignments below are
    " no class-based exception for it, they are a MOVE type conflict
    " (OBJECTS_MOVE_NOT_SUPPORTED on a system, "table, no header line" in
    " the transpiled runtime). So the box that was supposed to REPORT a
    " problem was the crash: nothing between here and the app's own main( )
    " catches it, and the roundtrip ended as a 500.
    " Decided BEFORE anything is assigned, which is the same rule
    " z2ui5_cl_ui5_srv_model=>delta_apply_field follows for the same reason
    " - a runtime error cannot be caught after the fact. A skipped component
    " simply is not a message part: the entry ends up without a text,
    " ui5_msg_box_format drops it, and the caller falls back to the DATA
    " renderer, which shows the whole structure including that component
    IF rtti_check_printable( val ) = abap_false.
      RETURN.
    ENDIF.

    CASE name.
      WHEN `ID` OR `MSGID` OR `ARBGB`.
        result-id = val.
      WHEN `NO` OR `NUMBER` OR `MSGNO` OR `TXTNR`.
        result-no = val.
      WHEN `MESSAGE` OR `TEXT`.
        result-text = val.
      WHEN `TYPE` OR `MSGTY` OR `M_SEVERITY`.
        result-type = val.
      WHEN `MESSAGE_V1` OR `MSGV1` OR `V1`.
        result-v1 = val.
      WHEN `MESSAGE_V2` OR `MSGV2` OR `V2`.
        result-v2 = val.
      WHEN `MESSAGE_V3` OR `MSGV3` OR `V3`.
        result-v3 = val.
      WHEN `MESSAGE_V4` OR `MSGV4` OR `V4`.
        result-v4 = val.
      WHEN `TIME_STMP`.
        " the one target that is not a string: a printable but non-numeric
        " value (`2026-09-16 10:00` in a char field of that name) converts
        " into the packed timestamp with CX_SY_CONVERSION_NO_NUMBER, which
        " is catchable where the MOVE conflict above is not - caught, and
        " the entry keeps no timestamp rather than costing the whole box
        TRY.
            result-timestampl = val.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
    ENDCASE.

  ENDMETHOD.

  METHOD check_is_rap_struct.

    DATA lt_attri TYPE abap_component_tab.
    DATA temp96 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp96.
          DATA temp97 TYPE REF TO cl_abap_tabledescr.
          DATA lo_line TYPE REF TO cl_abap_datadescr.
          DATA temp98 TYPE REF TO cl_abap_structdescr.
          DATA lt_comps TYPE abap_component_tab.
          DATA temp99 LIKE LINE OF lt_comps.
          DATA ls_comp LIKE REF TO temp99.
    lt_attri = rtti_get_t_attri_by_any( val ).



    LOOP AT lt_attri REFERENCE INTO ls_attri.
      CASE ls_attri->name.
        WHEN `%MSG` OR `%FAIL` OR `%OTHER`.
          result = abap_true.
          RETURN.
      ENDCASE.
    ENDLOOP.

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      " the component's descriptor is already in the attribute table - no
      " ASSIGN and no describe_by_data per component
      IF ls_attri->type->kind <> cl_abap_typedescr=>kind_table.
        CONTINUE.
      ENDIF.

      TRY.

          temp97 ?= ls_attri->type.

          lo_line = temp97->get_table_line_type( ).
          IF lo_line->kind <> cl_abap_typedescr=>kind_struct.
            CONTINUE.
          ENDIF.

          temp98 ?= lo_line.

          lt_comps = temp98->get_components( ).


          LOOP AT lt_comps REFERENCE INTO ls_comp.
            IF ls_comp->name = `%MSG` OR ls_comp->name = `%FAIL`.
              result = abap_true.
              RETURN.
            ENDIF.
          ENDLOOP.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap.

    DATA lv_kind TYPE string.
    DATA lv_is_row TYPE abap_bool.
    DATA lt_attri TYPE abap_component_tab.
    DATA temp100 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp100.
      FIELD-SYMBOLS <tab> TYPE any.
      FIELD-SYMBOLS <ftab> TYPE ANY TABLE.
      DATA temp101 TYPE REF TO cl_abap_tabledescr.
      DATA lo_line TYPE REF TO cl_abap_datadescr.
      FIELD-SYMBOLS <row> TYPE ANY.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.


    msg_get_rap_row( EXPORTING val         = val
                               entity_name = entity_name
                     IMPORTING messages    = result
                               is_row      = lv_is_row ).
    IF lv_is_row = abap_true.
      RETURN.
    ENDIF.


    lt_attri = rtti_get_t_attri_by_any( val ).


    LOOP AT lt_attri REFERENCE INTO ls_attri.

      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <tab>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF rtti_get_type_kind( <tab> ) <> cl_abap_datadescr=>typekind_table.
        CONTINUE.
      ENDIF.

      " guarded like data_render_tab, msg_get_internal and
      " data_get_headline - and here the symbol is LOOP-CARRIED, so an
      " ASSIGN that fails leaves it on the PREVIOUS component's table and
      " the rows below would be read out of that one

      UNASSIGN <ftab>.
      ASSIGN <tab> TO <ftab>.
      IF <ftab> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      " the row kind is a property of the table TYPE - decided once per
      " table, not asked of every row (same idea as msg_get_internal_tab)

      temp101 ?= ls_attri->type.

      lo_line = temp101->get_table_line_type( ).

      LOOP AT <ftab> ASSIGNING <row>.
        IF lo_line->type_kind = cl_abap_datadescr=>typekind_oref.
          IF <row> IS NOT INITIAL.
            TRY.
                INSERT LINES OF msg_get_t( <row> ) INTO TABLE result.
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
          ENDIF.
        ELSE.
          INSERT LINES OF msg_get_rap( val         = <row>
                                       entity_name = ls_attri->name ) INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_row.
    DATA lv_meta_built TYPE abap_bool.
    DATA lt_meta TYPE ty_t_name_value.
    FIELD-SYMBOLS <msg> TYPE any.
            DATA lt_one TYPE z2ui5_cl_utk_util_context=>ty_t_msg.
            FIELD-SYMBOLS <m> LIKE LINE OF lt_one.
    FIELD-SYMBOLS <fail> TYPE any.
      FIELD-SYMBOLS <cause> TYPE any.
        DATA lv_cause TYPE i.
        DATA lv_text TYPE string.
        DATA temp102 TYPE z2ui5_cl_utk_util_context=>ty_s_msg.
    CLEAR messages.
    is_row = abap_false.

    " the meta block is built LAZILY: msg_get_rap_meta walks the row's
    " components three times over (element/action/tky scans), and the
    " common row in a RAP response table carries neither a filled %MSG nor
    " a %FAIL - building the block up front threw that work away per row




    ASSIGN COMPONENT `%MSG` OF STRUCTURE val TO <msg>.
    IF sy-subrc = 0.
      is_row = abap_true.
      IF <msg> IS NOT INITIAL.
        lt_meta = msg_get_rap_meta( val ).
        lv_meta_built = abap_true.
        TRY.

            lt_one = msg_get_t( <msg> ).

            LOOP AT lt_one ASSIGNING <m>.
              <m>-t_meta = lt_meta.
            ENDLOOP.
            INSERT LINES OF lt_one INTO TABLE messages.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDIF.


    ASSIGN COMPONENT `%FAIL` OF STRUCTURE val TO <fail>.
    IF sy-subrc = 0.
      is_row = abap_true.

      ASSIGN COMPONENT `CAUSE` OF STRUCTURE <fail> TO <cause>.
      IF sy-subrc = 0.
        IF lv_meta_built = abap_false.
          lt_meta = msg_get_rap_meta( val ).
        ENDIF.
        " %FAIL-CAUSE is the enumeration IF_ABAP_BEHV=>T_FAIL_CAUSE (base
        " type i). An enumerated value does not convert to i - a plain MOVE
        " is the runtime error UC_OBJECTS_NOT_CONVERTIBLE - so it is read by
        " its name (a string template writes the name) and mapped to the
        " base value. Type kind `k` is the enumeration (literal: the
        " constant typekind_enum does not exist on 7.02).

        IF cl_abap_typedescr=>describe_by_data( <cause> )->type_kind = `k`.
          lv_cause = msg_get_rap_cause_value( |{ <cause> }| ).
        ELSE.
          lv_cause = <cause>.
        ENDIF.

        lv_text = msg_get_rap_fail_text( lv_cause ).
        IF entity_name IS NOT INITIAL.
          lv_text = |{ entity_name }: { lv_text }|.
        ENDIF.

        CLEAR temp102.
        temp102-type = `E`.
        temp102-text = lv_text.
        temp102-t_meta = lt_meta.
        INSERT temp102 INTO TABLE messages.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD get_comp_str.

    " printable first, then the assignment: the component comes out of a
    " structure this class did not declare, and a table or a nested
    " structure into a string is a MOVE type conflict, not an exception -
    " see msg_map, which learnt it the expensive way.
    " One chained AND and not the nested IFs z2ui5_cl_ui5_handler=>
    " request_context_info argues for: abaplint's if_in_if refuses the
    " nesting here (nothing sits between the two tests), and the second
    " operand is safe on a failed ASSIGN either way - ABAP evaluates a
    " logical expression left to right and stops once the result is decided
    FIELD-SYMBOLS <comp> TYPE any.
    ASSIGN COMPONENT comp OF STRUCTURE val TO <comp>.
    IF sy-subrc = 0 AND rtti_check_printable( <comp> ) = abap_true.
      result = <comp>.
    ENDIF.

  ENDMETHOD.

  METHOD scan_flag_prefix.

    DATA lv_kind TYPE string.
    DATA temp103 TYPE string.
    DATA lv_prefix LIKE temp103.
    DATA lv_off TYPE i.
      FIELD-SYMBOLS <sub> TYPE any.
    DATA lv_len TYPE i.
    DATA lt_attri TYPE abap_component_tab.
    DATA temp104 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp104.
      FIELD-SYMBOLS <flag> TYPE any.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    " a `-` in the prefix is a path, not part of a component name - no
    " component name can contain one: %ELEMENT-<field> and
    " %OP-%ACTION-<name> are components of the NESTED structures %ELEMENT
    " and %OP-%ACTION. Compared against the row's own component names, the
    " two RAP prefixes never matched, and no message ever carried its
    " element or action

    temp103 = prefix.

    lv_prefix = temp103.

    lv_off = find( val = lv_prefix
                         sub = `-` ).
    IF lv_off >= 0.

      ASSIGN COMPONENT lv_prefix(lv_off) OF STRUCTURE val TO <sub>.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      result = scan_flag_prefix( val    = <sub>
                                 prefix = substring( val = lv_prefix
                                                     off = lv_off + 1 ) ).
      RETURN.
    ENDIF.


    lv_len = strlen( lv_prefix ).

    lt_attri = rtti_get_t_attri_by_any( val ).


    LOOP AT lt_attri REFERENCE INTO ls_attri.
      IF strlen( ls_attri->name ) <= lv_len.
        CONTINUE.
      ENDIF.
      IF NOT ( lv_len = 0 OR ls_attri->name(lv_len) = lv_prefix ).
        CONTINUE.
      ENDIF.

      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <flag>.
      IF sy-subrc <> 0 OR <flag> IS INITIAL.
        CONTINUE.
      ENDIF.
      INSERT ls_attri->name+lv_len INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_element.

    DATA lt_suffix TYPE string_table.
    lt_suffix = scan_flag_prefix( val       = val
                                        prefix = `%ELEMENT-` ).
    result = concat_lines_of( table = lt_suffix
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_state_area.

    result = get_comp_str( val     = val
                           comp = `%STATE_AREA` ).

  ENDMETHOD.

  METHOD msg_get_rap_action.

    DATA lt_suffix TYPE string_table.
    DATA temp105 TYPE string.
    DATA temp106 TYPE string.
    lt_suffix = scan_flag_prefix( val       = val
                                        prefix = `%OP-%ACTION-` ).

    CLEAR temp105.

    READ TABLE lt_suffix INTO temp106 INDEX 1.
    IF sy-subrc = 0.
      temp105 = temp106.
    ENDIF.
    result = temp105.

  ENDMETHOD.

  METHOD msg_get_rap_pid.

    result = get_comp_str( val     = val
                           comp = `%PID` ).

  ENDMETHOD.

  METHOD msg_get_rap_cid.

    result = get_comp_str( val     = val
                           comp = `%CID` ).

  ENDMETHOD.

  METHOD msg_get_rap_tky.

    FIELD-SYMBOLS <tky> TYPE any.
    ASSIGN COMPONENT `%TKY` OF STRUCTURE val TO <tky>.
    IF sy-subrc <> 0 OR <tky> IS INITIAL.
      RETURN.
    ENDIF.
    result = msg_get_rap_flatten( <tky> ).

  ENDMETHOD.

  METHOD msg_get_rap_flatten.

    DATA lv_kind TYPE string.
    DATA lt_attri TYPE abap_component_tab.
    DATA lt_part TYPE string_table.
    DATA temp107 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp107.
      FIELD-SYMBOLS <comp> TYPE any.
      DATA lv_sub_kind TYPE string.
        DATA lv_sub TYPE string.
            DATA lv_str TYPE string.
            DATA temp108 LIKE LINE OF lt_part.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.


    lt_attri = rtti_get_t_attri_by_any( val ).




    LOOP AT lt_attri REFERENCE INTO ls_attri.

      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <comp>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.


      lv_sub_kind = rtti_get_type_kind( <comp> ).
      IF lv_sub_kind = cl_abap_datadescr=>typekind_struct1
          OR lv_sub_kind = cl_abap_datadescr=>typekind_struct2.

        lv_sub = msg_get_rap_flatten( <comp> ).
        IF lv_sub IS NOT INITIAL.
          INSERT lv_sub INTO TABLE lt_part.
        ENDIF.
      ELSEIF <comp> IS NOT INITIAL AND rtti_check_printable( <comp> ) = abap_true.
        " the printable test does what the TRY around this could not: a
        " TABLE component into the string below is a MOVE type conflict and
        " therefore a runtime error, which no CATCH takes (see msg_map). The
        " TRY stays for the conversions that ARE class-based - a character
        " value the packed/numeric target refuses
        TRY.

            lv_str = <comp>.

            temp108 = |{ ls_attri->name }={ lv_str }|.
            INSERT temp108 INTO TABLE lt_part.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDLOOP.

    result = concat_lines_of( table = lt_part
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_meta.

    DATA lv TYPE string.
      DATA temp109 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
      DATA temp110 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
      DATA temp111 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
      DATA temp112 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
      DATA temp113 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.
      DATA temp114 TYPE z2ui5_cl_utk_util_context=>ty_s_name_value.

    lv = msg_get_rap_element( val ).
    IF lv IS NOT INITIAL.

      CLEAR temp109.
      temp109-n = `element`.
      temp109-v = lv.
      INSERT temp109 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_state_area( val ).
    IF lv IS NOT INITIAL.

      CLEAR temp110.
      temp110-n = `state_area`.
      temp110-v = lv.
      INSERT temp110 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_action( val ).
    IF lv IS NOT INITIAL.

      CLEAR temp111.
      temp111-n = `action`.
      temp111-v = lv.
      INSERT temp111 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_pid( val ).
    IF lv IS NOT INITIAL.

      CLEAR temp112.
      temp112-n = `pid`.
      temp112-v = lv.
      INSERT temp112 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_cid( val ).
    IF lv IS NOT INITIAL.

      CLEAR temp113.
      temp113-n = `cid`.
      temp113-v = lv.
      INSERT temp113 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_tky( val ).
    IF lv IS NOT INITIAL.

      CLEAR temp114.
      temp114-n = `tky`.
      temp114-v = lv.
      INSERT temp114 INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_rap_fail_text.
    " the base values of IF_ABAP_BEHV=>T_FAIL_CAUSE, read on an S/4HANA
    " system (2026-11-13) - HTTP-like codes, not a running number
    DATA temp115 TYPE string.
    CASE cause.
      WHEN 0.
        temp115 = `Operation failed`.
      WHEN 401.
        temp115 = `Authorization failure`.
      WHEN 404.
        temp115 = `Entity not found`.
      WHEN 409.
        temp115 = `Concurrent modification`.
      WHEN 423.
        temp115 = `Entity is locked`.
      WHEN 424.
        temp115 = `Dependent operation failed`.
      WHEN 501.
        temp115 = `Operation not implemented`.
      WHEN 4221.
        temp115 = `Operation disabled`.
      WHEN 4222.
        temp115 = `Entity is read-only`.
      WHEN OTHERS.
        temp115 = |Operation failed (cause code { cause })|.
    ENDCASE.
    result = temp115.
  ENDMETHOD.

  METHOD rtti_get_t_attri_on_prem.

    DATA structdescr TYPE REF TO cl_abap_structdescr.
    DATA dfies       TYPE REF TO data.
    DATA s_dfies     TYPE ty_s_dfies.

    FIELD-SYMBOLS <dfies> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.

    DATA temp9           TYPE cl_abap_structdescr=>component_table.
    DATA comps           LIKE temp9.
    DATA temp10          TYPE REF TO cl_abap_structdescr.
    DATA lo_struct       LIKE temp10.
    DATA new_struct_desc TYPE REF TO cl_abap_structdescr.
    DATA new_table_desc  TYPE REF TO cl_abap_tabledescr.
    DATA comp            LIKE LINE OF comps.
    FIELD-SYMBOLS <value>      TYPE any.
    FIELD-SYMBOLS <value_dest> TYPE any.

    comps = temp9.

    temp10 ?= cl_abap_structdescr=>describe_by_name( `DFIES` ).

    lo_struct = temp10.
    comps = lo_struct->get_components( ).

    TRY.

        new_struct_desc = cl_abap_structdescr=>create( comps ).

        new_table_desc = cl_abap_tabledescr=>create( p_line_type  = new_struct_desc
                                                     p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA dfies TYPE HANDLE new_table_desc.

        ASSIGN dfies->* TO <dfies>.
        IF <dfies> IS NOT ASSIGNED.
          RETURN.
        ENDIF.

        IF tabname IS INITIAL.
          RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
            EXPORTING
              val = `RTTI_BY_NAME_TAB_INITIAL`.
        ENDIF.

        structdescr ?= cl_abap_structdescr=>describe_by_name( tabname ).
        <dfies> = structdescr->get_ddic_field_list( ).

        LOOP AT <dfies> ASSIGNING <line>.

          LOOP AT comps INTO comp.

            UNASSIGN <value>.
            ASSIGN COMPONENT comp-name OF STRUCTURE <line> TO <value>.
            IF <value> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            UNASSIGN <value_dest>.
            ASSIGN COMPONENT comp-name OF STRUCTURE s_dfies TO <value_dest>.
            IF <value_dest> IS NOT ASSIGNED.
              CONTINUE.
            ENDIF.

            <value_dest> = <value>.

            UNASSIGN <value>.
            UNASSIGN <value_dest>.

          ENDLOOP.

          INSERT s_dfies INTO TABLE result.
          CLEAR s_dfies.

        ENDLOOP.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_t_attri_on_cloud.

    DATA obj TYPE REF TO object.
    DATA lv_tabname TYPE c LENGTH 16.
    DATA lr_ddfields TYPE REF TO data.
    TYPES ty_c30 TYPE c LENGTH 30.
    TYPES temp5 TYPE STANDARD TABLE OF ty_c30 WITH DEFAULT KEY.
DATA names TYPE temp5.
    FIELD-SYMBOLS <any> TYPE any.
    FIELD-SYMBOLS <field> TYPE simple.
    FIELD-SYMBOLS <ddfields> TYPE ANY TABLE.
            DATA lv_method2 TYPE string.
            DATA workaround TYPE string.
            DATA temp116 TYPE REF TO cl_abap_structdescr.
    DATA lt_comp TYPE abap_component_tab.
    DATA temp117 LIKE LINE OF lt_comp.
    DATA lr_comp LIKE REF TO temp117.
      DATA lv_check_key LIKE abap_false.
      DATA temp118 LIKE sy-subrc.
      DATA temp119 TYPE z2ui5_cl_utk_util_context=>ty_s_dfies.

* convert to correct type,
    lv_tabname = tabname.

    TRY.
        TRY.

            lv_method2 = `XCO_CP_ABAP_DICTIONARY`.
            CALL METHOD (lv_method2)=>(`DATABASE_TABLE`)
              EXPORTING
                iv_name           = lv_tabname
              RECEIVING
                ro_database_table = obj.
            ASSIGN obj->(`IF_XCO_DATABASE_TABLE~FIELDS->IF_XCO_DBT_FIELDS_FACTORY~KEY`) TO <any>.
            IF sy-subrc  <> 0.
* fallback to RTTI, KEY field does not exist in S/4 2020
              RAISE EXCEPTION TYPE cx_sy_dyn_call_illegal_class.
            ENDIF.
            obj = <any>.
            CALL METHOD obj->(`IF_XCO_DBT_FIELDS~GET_NAMES`)
              RECEIVING
                rt_names = names.
          CATCH cx_sy_dyn_call_illegal_class.

            workaround = `DDFIELDS`.
            CREATE DATA lr_ddfields TYPE (workaround).
            ASSIGN lr_ddfields->* TO <ddfields>.
            ASSERT sy-subrc = 0.

            temp116 ?= cl_abap_typedescr=>describe_by_name( lv_tabname ).
            <ddfields> = temp116->get_ddic_field_list( ).
            LOOP AT <ddfields> ASSIGNING <any>.
              ASSIGN COMPONENT `KEYFLAG` OF STRUCTURE <any> TO <field>.
              IF sy-subrc <> 0 OR <field> <> abap_true.
                CONTINUE.
              ENDIF.
              ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <any> TO <field>.
              ASSERT sy-subrc = 0.
              INSERT <field> INTO TABLE names.
            ENDLOOP.
        ENDTRY.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.


    " by NAME: rtti_get_t_attri_by_any( tabname ) described the string
    " holding the name, and the cast to a structure failed every time

    lt_comp = rtti_get_t_attri_by_table_name( tabname ).


    LOOP AT lt_comp REFERENCE INTO lr_comp.


      lv_check_key = abap_false.

      READ TABLE names WITH KEY table_line = lr_comp->name TRANSPORTING NO FIELDS.
      temp118 = sy-subrc.
      IF temp118 = 0.
        lv_check_key = abap_true.
      ENDIF.


      CLEAR temp119.
      temp119-fieldname = lr_comp->name.
      temp119-rollname = lr_comp->name.
      temp119-keyflag = lv_check_key.
      temp119-scrtext_s = lr_comp->name.
      temp119-scrtext_m = lr_comp->name.
      temp119-scrtext_l = lr_comp->name.
      INSERT temp119 INTO TABLE result.

    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_t_dfies_by_table_name.

    IF check_abap_cloud( ) IS NOT INITIAL.
      result = rtti_get_t_attri_on_cloud( table_name ).
    ELSE.
      result = rtti_get_t_attri_on_prem( table_name ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_get_table_desrc.

    DATA ddtext TYPE c LENGTH 60.
      DATA lan LIKE sy-langu.
          DATA lv_tabname TYPE string.

    IF langu IS NOT SUPPLIED.

      lan = sy-langu.
    ELSE.
      lan = langu.
    ENDIF.

    IF check_abap_cloud( ) IS NOT INITIAL.

      ddtext = tabname.

    ELSE.

      TRY.

          lv_tabname = `dd02t`.
          SELECT SINGLE ddtext
            FROM (lv_tabname) INTO @ddtext
            WHERE tabname    = @tabname
              AND ddlanguage = @lan
            .
        CATCH cx_root ##NO_HANDLER.
          " DD02T not available (e.g. JS transpiler runtime) - fall
          " back to the table name below
      ENDTRY.

    ENDIF.

    IF ddtext IS NOT INITIAL.
      result = ddtext.
    ELSE.
      result = tabname.
    ENDIF.

  ENDMETHOD.

  METHOD bus_search_help_read.

    TYPES temp6 TYPE TABLE OF string.
DATA lt_result_tab TYPE temp6.
    DATA ls_comp       TYPE abap_componentdescr.
    DATA lt_comps      TYPE abap_component_tab.
    DATA lo_datadescr  TYPE REF TO cl_abap_datadescr.
    DATA lr_line       TYPE REF TO data.

    " data ls_shlp type shlp_descr.

    DATA lr_shlp       TYPE REF TO data.

    DATA lv_type TYPE string.
    FIELD-SYMBOLS <shlp> TYPE any.
    DATA lv_tabname TYPE c LENGTH 30.
    DATA lv_fieldname TYPE c LENGTH 30.
      DATA lv_fm TYPE string.
        DATA lr_t_shlp TYPE REF TO data.
        DATA lv_type2 TYPE string.
        FIELD-SYMBOLS <shlp2> TYPE STANDARD TABLE.
        FIELD-SYMBOLS <row2> TYPE any.
      DATA temp120 LIKE LINE OF ms_shlp-interface.
      DATA r_interface LIKE REF TO temp120.
        FIELD-SYMBOLS <any> TYPE any.
        FIELD-SYMBOLS <value> TYPE any.
    DATA interface LIKE LINE OF ms_shlp-interface.
        DATA temp121 TYPE z2ui5_cl_utk_util_context=>ty_shlp_descr-selopt.
        DATA temp122 LIKE LINE OF temp121.
        DATA temp28 TYPE z2ui5_cl_utk_util_context=>ty_ddshselopt-option.
    DATA fieldrop LIKE LINE OF ms_shlp-fieldprop.
      DATA default_value LIKE fieldrop-defaultval.
      DATA temp123 TYPE z2ui5_cl_utk_util_context=>ty_shlp_descr-selopt.
      DATA temp124 LIKE LINE OF temp123.
      DATA temp29 TYPE z2ui5_cl_utk_util_context=>ty_ddshselopt-option.
    DATA field_props LIKE LINE OF ms_shlp-fieldprop.
      DATA temp125 TYPE z2ui5_cl_utk_util_context=>ty_s_dfies_2.
      DATA temp126 TYPE z2ui5_cl_utk_util_context=>ty_s_dfies_2.
      DATA descption LIKE temp125.
    DATA temp127 LIKE sy-subrc.
    DATA temp128 LIKE sy-subrc.
    DATA temp129 LIKE sy-tabix.
    DATA strucdescr TYPE REF TO cl_abap_structdescr.
    DATA tabdescr TYPE REF TO cl_abap_tabledescr.
    FIELD-SYMBOLS <fs_target_tab> TYPE STANDARD TABLE.
    DATA result_line LIKE LINE OF lt_result_tab.
      FIELD-SYMBOLS <fs_line> TYPE data.
      DATA result_desc LIKE LINE OF mt_result_desc.
        FIELD-SYMBOLS <line_content> TYPE any.
    FIELD-SYMBOLS <tab> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.
      FIELD-SYMBOLS <row> TYPE any.
    lv_type = `SHLP_DESCR`.
    CREATE DATA lr_shlp TYPE (lv_type).

    ASSIGN lr_shlp->* TO <shlp>.



    lv_tabname = mv_table.
    lv_fieldname = mv_fname.

    IF ms_shlp IS INITIAL.
      " Suchhilfe lesen

      lv_fm = `F4IF_DETERMINE_SEARCHHELP`.
      CALL FUNCTION lv_fm
        EXPORTING
          tabname           = lv_tabname
          fieldname         = lv_fieldname
        IMPORTING
          shlp              = <shlp>
        EXCEPTIONS
          field_not_found   = 1
          no_help_for_field = 2
          inconsistent_help = 3
          error_message     = 4
          OTHERS            = 5.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |F4IF_DETERMINE_SEARCHHELP failed for { lv_tabname }-{ lv_fieldname }|.
      ENDIF.
      MOVE-CORRESPONDING <shlp> TO ms_shlp.

      IF ms_shlp-intdescr-issimple = abap_false.



        lv_type2 = `SHLP_DESCT`.
        CREATE DATA lr_t_shlp TYPE (lv_type2).

        ASSIGN lr_t_shlp->* TO <shlp2>.

        lv_fm = `F4IF_EXPAND_SEARCHHELP`.
        " shlp_top is typed SHLP_DESCR - pass the DDIC-typed result of
        " F4IF_DETERMINE_SEARCHHELP, not the local rebuild ms_shlp: a
        " function module called by name wants the exact type
        CALL FUNCTION lv_fm
          EXPORTING
            shlp_top      = <shlp>
          IMPORTING
            shlp_tab      = <shlp2>
          EXCEPTIONS
            " a MESSAGE TYPE E would end the request - on failure <shlp2>
            " stays empty and the collective help is used as it is
            error_message = 1
            OTHERS        = 2.


        READ TABLE <shlp2> INDEX 1 ASSIGNING <row2>.
        IF sy-subrc = 0.
          MOVE-CORRESPONDING <row2> TO ms_shlp.
        ENDIF.
      ENDIF.
    ENDIF.

    IF mr_data IS BOUND.
      " Values from Caller app to Interface Values


      LOOP AT ms_shlp-interface REFERENCE INTO r_interface WHERE value IS INITIAL.


        ASSIGN mr_data->* TO <any>.

        ASSIGN COMPONENT r_interface->shlpfield OF STRUCTURE <any> TO <value>.

        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        r_interface->value = <value>.

      ENDLOOP.
    ENDIF.

    " Interface Fixed Values to Selopt

    LOOP AT ms_shlp-interface INTO interface.

      " Match the name of the SH Field to the Input field name
      IF interface-valfield = mv_fname.
        mv_shlpfield = interface-shlpfield.
      ENDIF.

      IF interface-value IS NOT INITIAL.


        CLEAR temp121.
        temp121 = ms_shlp-selopt.

        temp122-shlpfield = interface-shlpfield.
        temp122-shlpname = interface-valtabname.

        IF interface-value CA `*`.
          temp28 = `CP`.
        ELSE.
          temp28 = `EQ`.
        ENDIF.
        temp122-option = temp28.
        temp122-sign = `I`.
        temp122-low = interface-value.
        INSERT temp122 INTO TABLE temp121.
        ms_shlp-selopt = temp121.

      ENDIF.

    ENDLOOP.


    LOOP AT ms_shlp-fieldprop INTO fieldrop.

      IF fieldrop-defaultval IS INITIAL.
        CONTINUE.
      ENDIF.


      default_value = fieldrop-defaultval.
      default_value = replace( val = default_value sub = `'` with = `` occ = 0 ).


      CLEAR temp123.
      temp123 = ms_shlp-selopt.

      temp124-shlpfield = fieldrop-fieldname.

      IF fieldrop-defaultval CA `*`.
        temp29 = `CP`.
      ELSE.
        temp29 = `EQ`.
      ENDIF.
      temp124-option = temp29.
      temp124-sign = `I`.
      temp124-low = default_value.
      INSERT temp124 INTO TABLE temp123.
      ms_shlp-selopt = temp123.

    ENDLOOP.

    CREATE DATA lr_shlp TYPE (lv_type).
    ASSIGN lr_shlp->* TO <shlp>.
    CLEAR: <shlp>.
    MOVE-CORRESPONDING ms_shlp TO <shlp>.

    lv_fm = `F4IF_SELECT_VALUES`.
    CALL FUNCTION lv_fm
      EXPORTING
        shlp           = <shlp>
        maxrecords     = iv_max_rows
        sort           = space
        call_shlp_exit = abap_true
      TABLES
        record_tab     = lt_result_tab
        recdescr_tab   = mt_result_desc
      EXCEPTIONS
        " a search help exit may send MESSAGE TYPE E - without this the
        " request ends there
        error_message  = 1
        OTHERS         = 2.
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |F4IF_SELECT_VALUES failed for { ms_shlp-shlpname }|.
    ENDIF.

    SORT ms_shlp-fieldprop BY shlplispos ASCENDING.


    LOOP AT ms_shlp-fieldprop INTO field_props WHERE shlplispos IS NOT INITIAL.


      CLEAR temp125.

      READ TABLE mt_result_desc INTO temp126 WITH KEY fieldname = field_props-fieldname.
      IF sy-subrc = 0.
        temp125 = temp126.
      ENDIF.

      descption = temp125.

      ls_comp-name  = descption-fieldname.
      ls_comp-type ?= cl_abap_datadescr=>describe_by_name( descption-rollname ).
      INSERT ls_comp INTO TABLE lt_comps.

    ENDLOOP.




    temp128 = sy-subrc.
    temp129 = sy-tabix.
    READ TABLE lt_comps WITH KEY name = `ROW_ID` TRANSPORTING NO FIELDS.
    temp127 = sy-subrc.
    sy-subrc = temp128.
    sy-tabix = temp129.
    IF NOT temp127 = 0.
      lo_datadescr ?= cl_abap_datadescr=>describe_by_name( `INT4` ).
      ls_comp-name  = `ROW_ID`.
      ls_comp-type ?= lo_datadescr.
      INSERT ls_comp INTO TABLE lt_comps.
    ENDIF.


    strucdescr = cl_abap_structdescr=>create( lt_comps ).


    tabdescr = cl_abap_tabledescr=>create( strucdescr ).

    IF mt_data IS NOT BOUND.
      CREATE DATA mt_data TYPE HANDLE tabdescr.
    ENDIF.


    ASSIGN mt_data->* TO <fs_target_tab>.

    CLEAR <fs_target_tab>.

    " we don`t want to lose all inputs in row ...
    IF ms_data_row IS NOT BOUND.
      CREATE DATA ms_data_row TYPE HANDLE strucdescr.
    ENDIF.


    LOOP AT lt_result_tab INTO result_line.

      CREATE DATA lr_line TYPE HANDLE strucdescr.

      ASSIGN lr_line->* TO <fs_line>.


      LOOP AT mt_result_desc INTO result_desc.


        ASSIGN COMPONENT result_desc-fieldname OF STRUCTURE <fs_line>
               TO <line_content>.

        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        IF result_desc-leng < result_desc-intlen.
          " internal and external representation differ
          " Unicode: halve the offset
          result_desc-offset = result_desc-offset / 2.
        ENDIF.

        TRY.
            <line_content> = result_line+result_desc-offset(result_desc-outputlen).
          CATCH cx_root.

            TRY.
                " String table will crash if value length <> outputlen
                <line_content> = result_line+result_desc-offset.
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
        ENDTRY.

      ENDLOOP.

      INSERT <fs_line> INTO TABLE <fs_target_tab>.

    ENDLOOP.

    " Set default values
    LOOP AT ms_shlp-interface INTO interface.

      IF interface-value IS NOT INITIAL.

        UNASSIGN <any>.
        ASSIGN ms_data_row->* TO <any>.
        ASSIGN COMPONENT interface-shlpfield OF STRUCTURE <any> TO <value>.

        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        <value> = interface-value.

      ENDIF.

    ENDLOOP.




    ASSIGN mt_data->* TO <tab>.

    LOOP AT <tab> ASSIGNING <line>.


      UNASSIGN <row>.
      ASSIGN COMPONENT 'ROW_ID' OF STRUCTURE <line> TO <row>.
      IF <row> IS ASSIGNED.
        <row> = sy-tabix.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD tab_get_where_by_dfies.

    DATA val TYPE string.

    DATA temp130 LIKE LINE OF it_dfies.
    DATA dfies LIKE REF TO temp130.
      FIELD-SYMBOLS <row> TYPE data.
      FIELD-SYMBOLS <value> TYPE any.
        DATA and TYPE string.
    LOOP AT it_dfies REFERENCE INTO dfies.

      IF NOT ( dfies->keyflag = abap_true OR dfies->fieldname = mv_check_tab_field ).
        CONTINUE.
      ENDIF.


      ASSIGN ms_data_row->* TO <row>.


      UNASSIGN <value>.
      ASSIGN COMPONENT dfies->fieldname OF STRUCTURE <row> TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF <value> IS INITIAL.
        CONTINUE.
      ENDIF.

      IF result IS NOT INITIAL.

        and = ` AND `.
      ENDIF.

      val = <value>.

      " the value goes into a literal of a dynamic WHERE: the escape character
      " first, then the LIKE wildcards, so that they match only themselves,
      " and a quote is doubled so that it cannot end the literal
      val = replace( val = val sub = `#` with = `##` occ = 0 ).
      val = replace( val = val sub = `%` with = `#%` occ = 0 ).
      val = replace( val = val sub = `_` with = `#_` occ = 0 ).
      val = replace( val = val sub = `'` with = `''` occ = 0 ).

      result = |{ result }{ and } ( { dfies->fieldname } LIKE '%{ val }%' ESCAPE '#' )|.

    ENDLOOP.

  ENDMETHOD.

  METHOD _get_e071k_tabkey.

    DATA lv_type       TYPE c LENGTH 1.
    DATA lv_tabkey     TYPE c LENGTH 999.
    DATA lv_tabkey_len TYPE i.
    DATA lv_field_len  TYPE i.

    DATA s_dfies LIKE LINE OF dfies.
      FIELD-SYMBOLS <value> TYPE any.
      DATA lo_value_type TYPE REF TO cl_abap_typedescr.
    LOOP AT dfies INTO s_dfies WHERE keyflag = abap_true.


      UNASSIGN <value>.
      ASSIGN COMPONENT s_dfies-fieldname OF STRUCTURE line TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.


      lo_value_type = cl_abap_typedescr=>describe_by_data( <value> ).
      lv_type = lo_value_type->type_kind.

      IF lv_type NA 'CDNT'.
        lv_tabkey+lv_tabkey_len = '*'.
        rv_tabkey = lv_tabkey.
        RETURN.
      ENDIF.

      lv_field_len = lo_value_type->length / cv_char_util_charsize.
      lv_tabkey+lv_tabkey_len(lv_field_len) = <value>.
      lv_tabkey_len = lv_tabkey_len + lv_field_len.

    ENDLOOP.

    " TABKEY is CHAR120: a longer key becomes generic at its last position.
    " Cutting at the first `_` anywhere in the key put the `*` outside the
    " 120 characters when that `_` came late, and the key was not generic
    IF lv_tabkey_len > 119.
      lv_tabkey+119 = '*'.
    ENDIF.
    rv_tabkey = lv_tabkey.
  ENDMETHOD.

  METHOD bus_tr_add.
      FIELD-SYMBOLS <e071> TYPE any.
      FIELD-SYMBOLS <t_e071k> TYPE STANDARD TABLE.
      FIELD-SYMBOLS <t_e071> TYPE STANDARD TABLE.
      DATA r_e071k TYPE REF TO data.
      DATA r_e071 TYPE REF TO data.
      DATA fb1 TYPE c LENGTH 27.
      DATA fb2 TYPE c LENGTH 25.
    IF check_abap_cloud( ) IS NOT INITIAL.

    ELSE.





      " We need to set the MANDT is necessary
      set_mandt( ir_data ).


      r_e071k = _set_e071k( ir_data      = ir_data
                                  iv_tabname   = iv_tabname
                                  is_transport = is_transport ).
      ASSIGN r_e071k->* TO <e071>.
      IF <e071> IS INITIAL.
        RETURN.
      ENDIF.


      r_e071 = _set_e071( iv_tabname   = iv_tabname
                                is_transport = is_transport ).

      ASSIGN r_e071k->* TO <t_e071k>.
      ASSIGN r_e071->* TO <t_e071>.


      fb1 = 'TR_APPEND_TO_COMM_OBJS_KEYS'.
      CALL FUNCTION fb1
        EXPORTING
          " the task: the keys belong to it, E071/E071K carry its number
          wi_trkorr     = is_transport-task
          iv_dialog     = abap_false
        TABLES
          wt_e071       = <t_e071>
          wt_e071k      = <t_e071k>
        EXCEPTIONS
          error_message = 1
          OTHERS        = 2.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ fb1 }: { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 } { sy-msgv3 } { sy-msgv4 }|.
      ENDIF.


      fb2 = 'TR_SORT_AND_COMPRESS_COMM'.
      CALL FUNCTION fb2
        EXPORTING
          iv_trkorr     = is_transport-task
        EXCEPTIONS
          error_message = 1
          OTHERS        = 2.
      IF sy-subrc <> 0.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val = |{ fb2 }: { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 } { sy-msgv3 } { sy-msgv4 }|.
      ELSEIF iv_commit = abap_true.
        COMMIT WORK AND WAIT.
      ENDIF.

    ENDIF.
  ENDMETHOD.

  METHOD _set_e071k.
    DATA t_e071k TYPE REF TO data.
    DATA s_e071k TYPE REF TO data.

    FIELD-SYMBOLS <t_e071k> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <s_e071k> TYPE any.
    FIELD-SYMBOLS <value>   TYPE any.
    FIELD-SYMBOLS <tab>     TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>    TYPE any.

    DATA t_comp TYPE abap_component_tab.
        DATA struct_desc TYPE REF TO cl_abap_structdescr.
        DATA table_desc TYPE REF TO cl_abap_tabledescr.
        DATA x TYPE REF TO cx_root.
    DATA dfies TYPE z2ui5_cl_utk_util_context=>ty_t_dfies.
    t_comp = rtti_get_t_attri_by_table_name( 'E071K' ).

    TRY.


        struct_desc = cl_abap_structdescr=>create( t_comp ).


        table_desc = cl_abap_tabledescr=>create( p_line_type  = struct_desc
                                                       p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA t_e071k TYPE HANDLE table_desc.
        CREATE DATA s_e071k TYPE HANDLE struct_desc.

        ASSIGN t_e071k->* TO <t_e071k>.
        ASSIGN s_e071k->* TO <s_e071k>.


      CATCH cx_root INTO x.
        " without the E071K line type nothing below can be filled - say why
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |E071K line type could not be built: { x->get_text( ) }|
            previous = x.
    ENDTRY.


    dfies = rtti_get_t_dfies_by_table_name( iv_tabname ).

*   is_transport-transport = assign_value( component = 'TRKORR'
*                                          structure = <s_e071k> ).                                         )

    ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = is_transport-task.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'PGMID' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = 'R3TR'.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'MASTERTYPE' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = 'TABU'.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJECT' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = 'TABU'.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'MASTERNAME' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = iv_tabname.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJNAME' OF STRUCTURE <s_e071k> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = iv_tabname.
    ENDIF.
    UNASSIGN <value>.

    ASSIGN ir_data->* TO <tab>.

*    IF <tab> IS INITIAL.
*      RETURN.
*    ENDIF.

    LOOP AT <tab> ASSIGNING <line>.

      UNASSIGN <value>.
      ASSIGN COMPONENT 'TABKEY' OF STRUCTURE <s_e071k> TO <value>.
      IF <value> IS NOT ASSIGNED.
        RETURN.
      ELSE.
        <value> = _get_e071k_tabkey( dfies = dfies
                                     line  = <line> ).
      ENDIF.

      INSERT <s_e071k> INTO TABLE <t_e071k>.

    ENDLOOP.

    result = t_e071k.
  ENDMETHOD.

  METHOD _set_e071.

    DATA t_e071 TYPE REF TO data.
    DATA s_e071 TYPE REF TO data.

    FIELD-SYMBOLS <t_e071> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <s_e071> TYPE any.
    FIELD-SYMBOLS <value>  TYPE any.

    DATA t_comp TYPE abap_component_tab.
        DATA struct_desc_new TYPE REF TO cl_abap_structdescr.
        DATA table_desc_new TYPE REF TO cl_abap_tabledescr.
    t_comp = rtti_get_t_attri_by_table_name( 'E071' ).

    TRY.


        struct_desc_new = cl_abap_structdescr=>create( t_comp ).


        table_desc_new = cl_abap_tabledescr=>create( p_line_type  = struct_desc_new
                                                           p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA t_e071 TYPE HANDLE table_desc_new.
        CREATE DATA s_e071 TYPE HANDLE struct_desc_new.

        ASSIGN t_e071->* TO <t_e071>.
        ASSIGN s_e071->* TO <s_e071>.

      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = is_transport-task.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'PGMID' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = 'R3TR'.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJECT' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = 'TABU'.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJ_NAME' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = iv_tabname.
    ENDIF.
    UNASSIGN <value>.
    ASSIGN COMPONENT 'OBJFUNC' OF STRUCTURE <s_e071> TO <value>.
    IF <value> IS NOT ASSIGNED.
      RETURN.
    ELSE.
      <value> = 'K'.
    ENDIF.
    UNASSIGN <value>.

    INSERT <s_e071> INTO TABLE <t_e071>.

    result = t_e071.

  ENDMETHOD.

  METHOD _read_e070.

    DATA lo_tab  TYPE REF TO data.
    DATA lo_line TYPE REF TO data.
    DATA ls_data TYPE ty_s_transport.

    FIELD-SYMBOLS <table> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <value> TYPE any.

    DATA table_name TYPE c LENGTH 4.
        DATA t_comp TYPE abap_component_tab.
        DATA new_struct_desc TYPE REF TO cl_abap_structdescr.
        DATA new_table_desc TYPE REF TO cl_abap_tabledescr.
        DATA where TYPE string.
    table_name = 'E070'.

    TRY.

        t_comp = rtti_get_t_attri_by_table_name( table_name ).


        new_struct_desc = cl_abap_structdescr=>create( t_comp ).


        new_table_desc = cl_abap_tabledescr=>create( p_line_type  = new_struct_desc
                                                           p_table_kind = cl_abap_tabledescr=>tablekind_std ).

        CREATE DATA lo_tab TYPE HANDLE new_table_desc.
        CREATE DATA lo_line TYPE HANDLE new_struct_desc.

        ASSIGN lo_tab->* TO <table>.
        ASSIGN lo_line->* TO <line>.


        where =
        |( TRFUNCTION EQ 'Q' ) AND ( TRSTATUS EQ 'D' ) AND ( KORRDEV EQ 'CUST' ) AND ( AS4USER EQ '{ sy-uname }' )|.

        SELECT trkorr
               trfunction
               trstatus
               tarsystem
               korrdev
               as4user
               as4date
               as4time
               strkorr
          FROM (table_name) INTO TABLE @<table>
          WHERE (where)
          .
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.
    IF <table> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    " the rows are TASKS (TRFUNCTION Q): TRKORR is the task, STRKORR the
    " request it belongs to - the other way round, as it was, bus_tr_add
    " wrote the keys under the request number
    LOOP AT <table> INTO <line>.

      UNASSIGN <value>.
      ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <line> TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ELSE.
        ls_data-task = <value>.
      ENDIF.

      UNASSIGN <value>.

      ASSIGN COMPONENT 'STRKORR' OF STRUCTURE <line> TO <value>.
      IF <value> IS NOT ASSIGNED.
        CONTINUE.
      ELSE.
        ls_data-transport = <value>.
      ENDIF.

      UNASSIGN <value>.

      INSERT ls_data INTO TABLE mt_data.

    ENDLOOP.

  ENDMETHOD.

  METHOD bus_tr_read.
      DATA lo_tab TYPE REF TO data.
      DATA lo_line TYPE REF TO data.
      FIELD-SYMBOLS <table> TYPE STANDARD TABLE.
      FIELD-SYMBOLS <line> TYPE any.
      FIELD-SYMBOLS <value> TYPE any.
      DATA table_name TYPE c LENGTH 4.
          DATA t_comp TYPE abap_component_tab.
          DATA new_struct_desc TYPE REF TO cl_abap_structdescr.
          DATA new_table_desc TYPE REF TO cl_abap_tabledescr.
          DATA index TYPE i.
          DATA line LIKE LINE OF mt_data.
              DATA where TYPE string.
        DATA temp131 TYPE sxco_transport.
        DATA lv_trkorr LIKE temp131.
        DATA lv_logon_langu TYPE abap_bool.
        DATA temp7 TYPE xsdboolean.
        FIELD-SYMBOLS <ls_data> LIKE LINE OF mt_data.

    IF check_abap_cloud( ) IS NOT INITIAL.

*          data(lo_current_user) = xco_cp=>sy->user( ).
*
*    DATA(lo_kind_filter) = xco_cp_transport=>filter->kind( xco_cp_transport=>kind->task ).
*    DATA(lo_owner_filter) = xco_cp_transport=>filter->owner( xco_cp_abap_sql=>constraint->equal( lo_current_user->name ) ).
*    DATA(lo_status_filter) = xco_cp_transport=>filter->status( xco_cp_transport=>status->modifiable ).
*    DATA(lo_type_filter) = xco_cp_transport=>filter->type( io_type = xco_cp_transport=>type->customizing_task ).
*    DATA(lt_transports) = xco_cp_cts=>transports->where( VALUE #( ( lo_kind_filter )
*                                                                  ( lo_owner_filter )
*                                                                  ( lo_status_filter )
*                                                                  ( lo_type_filter ) )
*    )->resolve( xco_cp_transport=>resolution->request ).
*
*    LOOP AT lt_transports INTO DATA(lo_transport).
*      DATA(lo_transport_request) = lo_transport->get_request( ).
*
*      DATA(prop) = lo_transport_request->properties( )->get( ).
*
*      DATA(tasks) = lo_transport_request->get_tasks( ).
*
*      LOOP AT tasks INTO DATA(task).
*
*        IF lo_current_user->name = task->properties( )->get_owner( )->name.
*
*          DATA(data) = VALUE ty_s_data( short_description = prop-short_description
*                                        transport         = lo_transport_request->value
*                                        task              = task->value ).
*          APPEND data TO mt_data.
*
*        ENDIF.
*
*      ENDLOOP.
*
*    ENDLOOP.

    ELSE.








      _read_e070( CHANGING mt_data = mt_data ).
      " no task - an empty dynamic WHERE would read every text of E07T
      IF mt_data IS INITIAL.
        RETURN.
      ENDIF.


      table_name = 'E07T'.

      TRY.

          t_comp = rtti_get_t_attri_by_table_name( table_name ).


          new_struct_desc = cl_abap_structdescr=>create( t_comp ).


          new_table_desc = cl_abap_tabledescr=>create( p_line_type  = new_struct_desc
                                                             p_table_kind = cl_abap_tabledescr=>tablekind_std ).

          CREATE DATA lo_tab TYPE HANDLE new_table_desc.
          CREATE DATA lo_line TYPE HANDLE new_struct_desc.

          ASSIGN lo_tab->* TO <table>.
          ASSIGN lo_line->* TO <line>.


          index = 0.

          " the description shown is the one of the request

          LOOP AT mt_data INTO line.
            index = index + 1.
            IF index = 1.

              where = |TRKORR EQ { filter_sql_quote( line-transport ) }|.
            ELSE.
              where = |{ where } OR TRKORR EQ { filter_sql_quote( line-transport ) }|.
            ENDIF.
            where = |( { where } )|.
          ENDLOOP.

          SELECT trkorr
                 langu
                 as4text
            FROM (table_name) INTO TABLE @<table>
            WHERE (where)
            .
          IF sy-subrc <> 0.
            RETURN.
          ENDIF.

        CATCH cx_root ##NO_HANDLER.
      ENDTRY.

      IF <table> IS NOT ASSIGNED.
        RETURN.
      ENDIF.

      " every task of a request gets its text - the logon language wins,
      " another language only fills a text that is still empty
      LOOP AT <table> INTO <line>.

        UNASSIGN <value>.
        ASSIGN COMPONENT 'TRKORR' OF STRUCTURE <line> TO <value>.
        IF <value> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.

        temp131 = <value>.

        lv_trkorr = temp131.

        UNASSIGN <value>.
        ASSIGN COMPONENT 'LANGU' OF STRUCTURE <line> TO <value>.


        temp7 = boolc( <value> IS ASSIGNED AND <value> = sy-langu ).
        lv_logon_langu = temp7.

        UNASSIGN <value>.
        ASSIGN COMPONENT 'AS4TEXT' OF STRUCTURE <line> TO <value>.
        IF <value> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.


        LOOP AT mt_data ASSIGNING <ls_data> WHERE transport = lv_trkorr.
          IF <ls_data>-short_description IS INITIAL OR lv_logon_langu = abap_true.
            <ls_data>-short_description = <value>.
          ENDIF.
        ENDLOOP.

      ENDLOOP.

    ENDIF.

  ENDMETHOD.

  METHOD set_mandt.

    FIELD-SYMBOLS <tab>  TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line> TYPE any.
      FIELD-SYMBOLS <row> TYPE any.

    ASSIGN ir_data->* TO <tab>.

    LOOP AT <tab> ASSIGNING <line>.


      UNASSIGN <row>.
      ASSIGN COMPONENT `MANDT` OF STRUCTURE <line> TO <row>.
      IF <row> IS ASSIGNED.

        TRY.
            <row> = sy-mandt.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD zip_pack.

    DATA lo_zip TYPE REF TO object.
        DATA ls_file LIKE LINE OF files.
        DATA x TYPE REF TO cx_root.

    TRY.

        CREATE OBJECT lo_zip TYPE ('CL_ABAP_ZIP').

        LOOP AT files INTO ls_file.
          CALL METHOD lo_zip->('ADD')
            EXPORTING
              name    = ls_file-name
              content = ls_file-content.
        ENDLOOP.
        CALL METHOD lo_zip->('SAVE')
          RECEIVING
            zip = result.


      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error EXPORTING val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD xml_reader_create.
        DATA x TYPE REF TO cx_root.

    TRY.
        " no option set: as it comes, the reader reports a text of blanks
        " only where it is the whole content of an element and leaves out
        " the indentation between two elements - what a caller wants
        result = cl_sxml_string_reader=>create( val ).

      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `XML_READER_ERROR - the document cannot be read`
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD xml_reader_next.

    DATA lo_reader TYPE REF TO if_sxml_reader.
                DATA temp132 TYPE z2ui5_cl_utk_util_context=>ty_s_xml_attribute.
        DATA x TYPE REF TO cx_root.

    CLEAR kind.
    CLEAR name.
    CLEAR value.
    CLEAR t_attribute.

    TRY.
        lo_reader ?= reader.
        lo_reader->next_node( ).

        CASE lo_reader->node_type.
          WHEN if_sxml_node=>co_nt_element_open.
            kind = cs_xml_node-open.
            name = lo_reader->name.
            IF t_attribute IS SUPPLIED.
              " next_attribute( ) walks the attributes of the element the
              " reader stands on and leaves the attribute kind behind the
              " last one - the way that is there since 7.02
              DO.
                lo_reader->next_attribute( ).
                IF lo_reader->node_type <> if_sxml_node=>co_nt_attribute.
                  EXIT.
                ENDIF.

                CLEAR temp132.
                temp132-name = lo_reader->name.
                temp132-value = lo_reader->value.
                INSERT temp132 INTO TABLE t_attribute.
              ENDDO.
            ENDIF.
          WHEN if_sxml_node=>co_nt_element_close.
            kind = cs_xml_node-close.
            name = lo_reader->name.
          WHEN if_sxml_node=>co_nt_value.
            kind = cs_xml_node-value.
            value = lo_reader->value.
          WHEN OTHERS.
            " co_nt_final, and whatever a later release may add
            kind = cs_xml_node-end.
        ENDCASE.


      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `XML_READER_ERROR - the document is not well-formed XML`
            previous = x.
    ENDTRY.

  ENDMETHOD.

  METHOD zip_unpack.

    CONSTANTS lc_signature TYPE x LENGTH 2 VALUE '504B'.
    DATA lo_zip    TYPE REF TO object.
    DATA lv_name   TYPE string.
    DATA lv_error  TYPE string.
    DATA ls_result LIKE LINE OF result.

    FIELD-SYMBOLS <files> TYPE ANY TABLE.
    FIELD-SYMBOLS <file>  TYPE any.
    FIELD-SYMBOLS <name>  TYPE any.
        DATA x TYPE REF TO cx_root.

    " every ZIP archive starts with PK. Checked here, for the same answer
    " on every runtime: what the ZIP class does with other bytes differs,
    " and the transpiled one takes them without a word
    IF xstrlen( val ) < 4 OR val(2) <> lc_signature.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
    ENDIF.

    TRY.

        CREATE OBJECT lo_zip TYPE ('CL_ABAP_ZIP').
        " LOAD and GET report a broken archive with a classic exception -
        " not taken here, it ends the program with a dump, and a file a
        " user uploads is broken often enough (cut off, or damaged)
        CALL METHOD lo_zip->('LOAD')
          EXPORTING
            zip             = val
          EXCEPTIONS
            zip_parse_error = 1
            OTHERS          = 2.
        IF sy-subrc <> 0.
          lv_error = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
        ELSE.
          ASSIGN lo_zip->('FILES') TO <files>.
          LOOP AT <files> ASSIGNING <file>.
            ASSIGN COMPONENT `NAME` OF STRUCTURE <file> TO <name>.
            lv_name = <name>.

            CLEAR ls_result.
            ls_result-name = lv_name.
            CALL METHOD lo_zip->('GET')
              EXPORTING
                name                    = lv_name
              IMPORTING
                content                 = ls_result-content
              EXCEPTIONS
                zip_index_error         = 1
                zip_decompression_error = 2
                OTHERS                  = 3.
            IF sy-subrc <> 0.
              lv_error = |ZIP_PARSE_ERROR - the file { lv_name } of the archive cannot be unpacked|.
              EXIT.
            ENDIF.
            INSERT ls_result INTO TABLE result.
          ENDLOOP.
        ENDIF.


      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `ZIP_PARSE_ERROR - the ZIP archive cannot be read`
            previous = x.
    ENDTRY.

    " raised behind the TRY: in it, the handler above would wrap it again
    IF lv_error IS NOT INITIAL.
      CLEAR result.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = lv_error.
    ENDIF.

  ENDMETHOD.

  METHOD zip_load.

    CONSTANTS lc_signature TYPE x LENGTH 2 VALUE '504B'.
    DATA lv_error TYPE string.
        DATA x TYPE REF TO cx_root.

    IF xstrlen( val ) < 4 OR val(2) <> lc_signature.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
    ENDIF.

    TRY.
        CREATE OBJECT result TYPE ('CL_ABAP_ZIP').
        " a broken archive is reported with a classic exception, which
        " would end the program with a dump
        CALL METHOD result->('LOAD')
          EXPORTING
            zip             = val
          EXCEPTIONS
            zip_parse_error = 1
            OTHERS          = 2.
        IF sy-subrc <> 0.
          lv_error = `ZIP_PARSE_ERROR - the data is no ZIP archive`.
        ENDIF.

      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = `ZIP_PARSE_ERROR - the ZIP archive cannot be read`
            previous = x.
    ENDTRY.
    IF lv_error IS NOT INITIAL.
      CLEAR result.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = lv_error.
    ENDIF.

  ENDMETHOD.

  METHOD zip_names.

    FIELD-SYMBOLS <files> TYPE ANY TABLE.
    FIELD-SYMBOLS <file>  TYPE any.
    FIELD-SYMBOLS <name>  TYPE any.
      DATA temp133 LIKE LINE OF result.

    ASSIGN zip->('FILES') TO <files>.
    IF <files> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    LOOP AT <files> ASSIGNING <file>.
      ASSIGN COMPONENT `NAME` OF STRUCTURE <file> TO <name>.

      temp133 = <name>.
      INSERT temp133 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD zip_get.

    DATA lv_name TYPE string.
        DATA lv_subrc LIKE sy-subrc.
        DATA x TYPE REF TO cx_root.

    lv_name = name.
    TRY.
        CALL METHOD zip->('GET')
          EXPORTING
            name                    = lv_name
          IMPORTING
            content                 = result
          EXCEPTIONS
            zip_index_error         = 1
            zip_decompression_error = 2
            OTHERS                  = 3.

        lv_subrc = sy-subrc.

      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |ZIP_PARSE_ERROR - the file { lv_name } of the archive cannot be unpacked|
            previous = x.
    ENDTRY.
    IF lv_subrc <> 0.
      CLEAR result.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |ZIP_PARSE_ERROR - the file { lv_name } of the archive cannot be unpacked|.
    ENDIF.

  ENDMETHOD.

  METHOD c_get_codepoints.

    DATA lv_x     TYPE xstring.
    DATA lv_byte  TYPE i.
    DATA lv_cp    TYPE i.
    DATA lv_more  TYPE i.
    DATA lv_off   TYPE i.
    DATA lv_high  TYPE i.
    DATA lv_lines TYPE i.

    " the UTF-8 bytes, decoded by hand: the one conversion every release
    " and the transpiler have, and no character-code API is needed
    DATA temp134 TYPE string.
    DATA lv_len TYPE i.
    temp134 = val.
    lv_x = conv_get_xstring_by_string( temp134 ).

    lv_len = xstrlen( lv_x ).

    WHILE lv_off < lv_len.

      lv_byte = lv_x+lv_off(1).
      lv_off = lv_off + 1.
      IF lv_byte < 128.
        lv_cp = lv_byte.
        lv_more = 0.
      ELSEIF lv_byte < 224.
        lv_cp = lv_byte MOD 32.
        lv_more = 1.
      ELSEIF lv_byte < 240.
        lv_cp = lv_byte MOD 16.
        lv_more = 2.
      ELSE.
        lv_cp = lv_byte MOD 8.
        lv_more = 3.
      ENDIF.

      DO lv_more TIMES.
        IF lv_off >= lv_len.
          EXIT.
        ENDIF.
        lv_byte = lv_x+lv_off(1).
        lv_off = lv_off + 1.
        lv_cp = lv_cp * 64 + ( lv_byte MOD 64 ).
      ENDDO.

      " a converter that writes a surrogate pair as two three-byte
      " sequences (CESU-8): the low half joins the high half before it
      IF lv_cp >= 56320 AND lv_cp <= 57343 AND lv_high > 0.
        lv_cp = 65536 + ( lv_high - 55296 ) * 1024 + ( lv_cp - 56320 ).
        lv_lines = lines( result ).
        DELETE result INDEX lv_lines.
      ENDIF.
      IF lv_cp >= 55296 AND lv_cp <= 56319.
        lv_high = lv_cp.
      ELSE.
        lv_high = 0.
      ENDIF.

      INSERT lv_cp INTO TABLE result.

    ENDWHILE.

  ENDMETHOD.

  METHOD c_escape_xml.
          DATA temp135 TYPE xstring.
      DATA lv_off TYPE i.
      DATA lv_len TYPE i.

    " one CA scan up front: replace( occ = 0 ) copies the whole string on
    " every call even when nothing matches, and a value without any special
    " character is the COMMON case - that made every attribute value pay for
    " seven full copies. A value that does carry one still runs all seven
    " replaces below, unchanged
    IF gv_xml_escape_specials IS INITIAL.
      " the XML-illegal control characters as one string, so the CA scan
      " stays a single statement; built from their UTF-8 bytes. Behind them
      " the two non-characters U+FFFE and U+FFFF (EF BF BE, EF BF BF): a
      " legacy long text through a broken codepage conversion carries them,
      " and the XMLView parser refuses the whole document for one of them
      TRY.

          temp135 = `000102030405060708` && `0B0C` && `0E0F101112131415161718191A1B1C1D1E1F` && `EFBFBE` && `EFBFBF`.
          gv_xml_escape_controls = conv_get_string_by_xstring(
              temp135 ).
        CATCH z2ui5_cx_utk_util_error.
          " No codepage API here (UNSUPPORTED_CODEPAGE_API). Degrade instead of
          " failing: the set stays empty, the CA scan below then matches no
          " control character and the drop loop never runs, while `&`, `<`, `>`,
          " `"`, newline, CR and tab are escaped exactly as before. Dropping
          " those 30 exotic bytes is a repair for legacy long texts, not a
          " correctness requirement of the view - so losing it must not cost
          " the render. Before this, a missing class raised out of the utility
          " and took down every view on the first escape of the process.
          CLEAR gv_xml_escape_controls.
      ENDTRY.
      gv_xml_escape_specials = `&<>"`
          && cv_char_util_newline
          && cv_char_util_cr_lf(1)
          && cv_char_util_horizontal_tab
          && gv_xml_escape_controls.
    ENDIF.
    result = val.
    IF result NA gv_xml_escape_specials.
      RETURN.
    ENDIF.

    result = replace( val  = result
                      sub  = `&`
                      with = `&amp;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `<`
                      with = `&lt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `>`
                      with = `&gt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `"`
                      with = `&quot;`
                      occ  = 0 ).
    " whitespace as character references - a literal LF/CR/TAB in an attribute
    " value is turned into a plain space by XML attribute-value normalization,
    " so line breaks (e.g. a two-line noDataText) would silently disappear
    result = replace( val  = result
                      sub  = cv_char_util_newline
                      with = `&#xA;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_cr_lf(1)
                      with = `&#xD;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_horizontal_tab
                      with = `&#x9;`
                      occ  = 0 ).

    " what is left of the control range is illegal in XML 1.0 outright -
    " U+0000-U+0008, U+000B, U+000C, U+000E-U+001F cannot even be written
    " as character references, and UI5's XMLView parser rejects the whole
    " document over one such byte (a form feed or record separator out of a
    " legacy long text blanks the view). They carry no meaning in an
    " attribute value, so they are dropped. Only reached for a value that
    " passed the CA scan above - see gv_xml_escape_specials
    IF result CA gv_xml_escape_controls.
      " one replace per character, no regex: [[:cntrl:]] is not a class every
      " runtime this code runs on knows (the transpiled one left every byte
      " in place), and this branch is the rare one

      lv_off = 0.

      lv_len = strlen( gv_xml_escape_controls ).
      WHILE lv_off < lv_len.
        result = replace( val  = result
                          sub  = gv_xml_escape_controls+lv_off(1)
                          with = ``
                          occ  = 0 ).
        lv_off = lv_off + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD file_get_mimetype.

    DATA lv_name TYPE string.
    TYPES temp7 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_parts TYPE temp7.
    DATA lv_ext LIKE LINE OF lt_parts.
    FIELD-SYMBOLS <temp30> LIKE LINE OF lt_parts.
    DATA temp31 LIKE sy-tabix.
    lv_name = to_lower( c_trim( val ) ).


    SPLIT lv_name AT `.` INTO TABLE lt_parts.
    " no name, no extension - an empty name splits into no part at all
    IF lt_parts IS INITIAL.
      result = `application/octet-stream`.
      RETURN.
    ENDIF.



    temp31 = sy-tabix.
    READ TABLE lt_parts INDEX lines( lt_parts ) ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_ext = <temp30>.

    CASE lv_ext.
      WHEN `txt` OR `text` OR `log` OR `md`.
        result = `text/plain`.
      WHEN `html` OR `htm`.
        result = `text/html`.
      WHEN `css`.
        result = `text/css`.
      WHEN `csv`.
        result = `text/csv`.
      WHEN `js` OR `mjs`.
        result = `text/javascript`.
      WHEN `json`.
        result = `application/json`.
      WHEN `xml`.
        result = `application/xml`.
      WHEN `pdf`.
        result = `application/pdf`.
      WHEN `zip`.
        result = `application/zip`.
      WHEN `png`.
        result = `image/png`.
      WHEN `jpg` OR `jpeg`.
        result = `image/jpeg`.
      WHEN `gif`.
        result = `image/gif`.
      WHEN `svg`.
        result = `image/svg+xml`.
      WHEN `webp`.
        result = `image/webp`.
      WHEN `ico`.
        result = `image/x-icon`.
      WHEN `mp3`.
        result = `audio/mpeg`.
      WHEN `mp4`.
        result = `video/mp4`.
      WHEN `woff`.
        result = `font/woff`.
      WHEN `woff2`.
        result = `font/woff2`.
      WHEN `ttf`.
        result = `font/ttf`.
      WHEN `otf`.
        result = `font/otf`.
      WHEN `xlsx`.
        result = `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.
      WHEN `xls`.
        result = `application/vnd.ms-excel`.
      WHEN `docx`.
        result = `application/vnd.openxmlformats-officedocument.wordprocessingml.document`.
      WHEN `doc`.
        result = `application/msword`.
      WHEN `pptx`.
        result = `application/vnd.openxmlformats-officedocument.presentationml.presentation`.
      WHEN `ppt`.
        result = `application/vnd.ms-powerpoint`.
      WHEN OTHERS.
        result = `application/octet-stream`.
    ENDCASE.

  ENDMETHOD.

  METHOD time_stampl_to_tz.

    DATA lv_tz TYPE c LENGTH 6.

    CLEAR date.
    CLEAR time.
    lv_tz = time_check_zone( tz ).

    " 8: the zone is not in TTZZ, 12: the time stamp is no valid one
    CONVERT TIME STAMP val TIME ZONE lv_tz INTO DATE date TIME time.
    IF sy-subrc >= 8.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |TIME_STAMPL_TO_TZ: { val } cannot be converted to time zone { lv_tz } (sy-subrc { sy-subrc })|.
    ENDIF.

  ENDMETHOD.

  METHOD time_check_zone.

    result = c_trim( tz ).
    IF strlen( result ) > 6.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = |{ result } is no SAP time zone key (TTZZ, at most six characters)|.
    ENDIF.

  ENDMETHOD.

  METHOD currency_get_decimals.

    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.
    DATA lv_key TYPE string.
          DATA lv_tab TYPE string.

    result = 2.

    lv_key = to_upper( c_trim( currency ) ).
    IF lv_key IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        IF check_abap_cloud( ) = abap_true.

          lv_tab = `I_CURRENCY`.
        ELSE.
          lv_tab = `TCURX`.
        ENDIF.
        CREATE DATA lr_row TYPE (lv_tab).
        ASSIGN lr_row->* TO <row>.
        IF check_abap_cloud( ) = abap_true.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF @<row>
            WHERE currency = @lv_key
            .
        ELSE.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF @<row>
            WHERE currkey = @lv_key
            .
        ENDIF.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        ASSIGN COMPONENT `DECIMALS` OF STRUCTURE <row> TO <comp>.
        IF <comp> IS NOT ASSIGNED.
          ASSIGN COMPONENT `CURRDEC` OF STRUCTURE <row> TO <comp>.
        ENDIF.
        IF <comp> IS ASSIGNED.
          result = <comp>.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
        " no table to read - the rule of the system: two
    ENDTRY.

  ENDMETHOD.

  METHOD unit_get_decimals.

    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.
    DATA lv_key TYPE string.
          DATA lv_tab TYPE string.

    result = -1.

    lv_key = to_upper( c_trim( unit ) ).
    IF lv_key IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        IF check_abap_cloud( ) = abap_true.

          lv_tab = `I_UNITOFMEASURE`.
        ELSE.
          lv_tab = `T006`.
        ENDIF.
        CREATE DATA lr_row TYPE (lv_tab).
        ASSIGN lr_row->* TO <row>.
        IF check_abap_cloud( ) = abap_true.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF @<row>
            WHERE unitofmeasure = @lv_key
            .
        ELSE.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF @<row>
            WHERE msehi = @lv_key
            .
        ENDIF.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        " the decimals for display - the view names them one way, T006 another
        ASSIGN COMPONENT `UNITOFMEASUREDSPNMBROFDCMLS` OF STRUCTURE <row> TO <comp>.
        IF <comp> IS NOT ASSIGNED.
          ASSIGN COMPONENT `DECAN` OF STRUCTURE <row> TO <comp>.
        ENDIF.
        IF <comp> IS ASSIGNED.
          result = <comp>.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
        " no table to read - unknown
    ENDTRY.

  ENDMETHOD.

  METHOD db_reset_table_buffer.

    DATA lv_fm      TYPE c LENGTH 30 VALUE `SBUF_GENERIC_RESET`.
    DATA lv_tabname TYPE c LENGTH 30.

    IF check_abap_cloud( ) = abap_true.
      RETURN.
    ENDIF.

    lv_tabname = val.
    " called by name, so the class compiles where the module does not exist
    TRY.
        CALL FUNCTION lv_fm
          EXPORTING
            sync    = abap_true
            tabname = lv_tabname
          EXCEPTIONS
            error_message = 1
            OTHERS        = 2.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD check_msg_container.

    DATA lv_kind TYPE string.
    DATA temp8 TYPE xsdboolean.
    lv_kind = rtti_get_type_kind( val ).

    temp8 = boolc( lv_kind = cl_abap_datadescr=>typekind_table OR lv_kind = cl_abap_datadescr=>typekind_struct1 OR lv_kind = cl_abap_datadescr=>typekind_struct2 OR lv_kind = cl_abap_datadescr=>typekind_oref ).
    result = temp8.

  ENDMETHOD.

  METHOD filter_token_fill.

    " built by concatenation, not REPLACE ... WITH: LOW and HIGH are data,
    " and the transpiled runtime reads a WITH text like a regex replacement
    " ( `$&`, `$$`, `\{` change - backlog item runtime-replace-with-literal ).
    " HIGH first: a LOW that spells `{HIGH}` is then never substituted a
    " second time ( {LOW} stands before {HIGH} in every template )
    DATA lv_off  TYPE i.
    DATA lv_rest TYPE i.

    result = template.
    lv_off = find( val = result
                   sub = `{HIGH}` ).
    IF lv_off >= 0.
      lv_rest = lv_off + 6.
      result = substring( val = result
                          len = lv_off ) && high && substring( val = result
                                                               off = lv_rest ).
    ENDIF.
    lv_off = find( val = result
                   sub = `{LOW}` ).
    IF lv_off >= 0.
      lv_rest = lv_off + 5.
      result = substring( val = result
                          len = lv_off ) && low && substring( val = result
                                                              off = lv_rest ).
    ENDIF.

  ENDMETHOD.

  METHOD hash_string.

    IF gv_hash_absent = abap_true.
      result = val.
      RETURN.
    ENDIF.
    result = hash_string_by_class( val       = val
                                   classname = `CL_ABAP_MESSAGE_DIGEST` ).
    IF result IS INITIAL.
      " no digest class, or one that cannot answer: the text itself, which
      " compares exactly as before
      gv_hash_absent = abap_true.
      result = val.
    ENDIF.

  ENDMETHOD.

  METHOD hash_string_by_class.

    DATA lv_classname TYPE string.
    DATA lv_data      TYPE string.
    DATA lv_algorithm TYPE string.

    lv_classname = classname.
    lv_data      = val.
    lv_algorithm = `SHA256`.
    TRY.
        CALL METHOD (lv_classname)=>calculate_hash_for_char
          EXPORTING
            if_algorithm  = lv_algorithm
            if_data       = lv_data
          IMPORTING
            ef_hashstring = result.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD itab_filter_check_text.

    IF ignore_case = abap_true.
      IF to_upper( text ) CS search.
        result = abap_true.
      ENDIF.
    ELSEIF find( val = text
                 sub = search ) >= 0.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_by_oref_attri.

    FIELD-SYMBOLS <comp> TYPE any.
    DATA lt_attri_o TYPE abap_attrdescr_tab.
    DATA temp136 LIKE LINE OF lt_attri_o.
    DATA ls_attri_o LIKE REF TO temp136.

    result = is_msg.

    lt_attri_o = rtti_get_t_attri_by_oref( io_obj ).


    LOOP AT lt_attri_o REFERENCE INTO ls_attri_o "#EC CI_SORTSEQ
         WHERE visibility = cv_objectdescr_public.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - the loop-carried case (see
      " error_get_attributes). Here a stale 0 maps the PREVIOUS attribute's
      " value onto this one's name, i.e. a message id, number or placeholder
      " taken from the wrong attribute
      UNASSIGN <comp>.
      ASSIGN io_obj->(ls_attri_o->name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      result = msg_map( name = ls_attri_o->name
                        val  = <comp>
                        msg  = result ).
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_internal_tab.

    " the RAP shape is a property of the ROW TYPE: decided on the first
    " structured row and handed down, not asked of every row - the check
    " describes every table component of a row, which a business table of a
    " few thousand rows paid a few thousand times before the box even
    " decided it carries no message at all
    DATA lv_rap LIKE abap_false.
    DATA lv_first LIKE abap_true.
    FIELD-SYMBOLS <row> TYPE ANY.
        DATA lv_row_kind TYPE string.
    lv_rap = abap_false.

    lv_first = abap_true.

    LOOP AT it_tab ASSIGNING <row>.
      IF lv_first = abap_true.
        lv_first = abap_false.

        lv_row_kind = rtti_get_type_kind( <row> ).
        IF lv_row_kind = cl_abap_datadescr=>typekind_struct1
            OR lv_row_kind = cl_abap_datadescr=>typekind_struct2.
          lv_rap = check_is_rap_struct( <row> ).
        ENDIF.
      ENDIF.
      IF lv_rap = abap_true AND <row> IS NOT INITIAL.
        INSERT LINES OF msg_get_rap( <row> ) INTO TABLE result.
      ELSE.
        INSERT LINES OF msg_get_internal( val          = <row>
                                          iv_check_rap = abap_false ) INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD xml_srtti_parse_pair.
    DATA srtti TYPE REF TO object.
    DATA rtti_type TYPE REF TO cl_abap_typedescr.
    DATA lo_datadescr TYPE REF TO cl_abap_datadescr.
    FIELD-SYMBOLS <variable> TYPE data.

    " both documents come from the database - nothing is deserialized before
    " each is known to hold S-RTTI objects only (the data document too: the
    " type it is read into can hold object references)
    IF xml_srtti_check_classes( iv_type ) = abap_false OR xml_srtti_check_classes( iv_data ) = abap_false.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `The stored document names a class that is not part of S-RTTI - it is not read`.
    ENDIF.


    CALL TRANSFORMATION id SOURCE XML iv_type RESULT srtti = srtti.
    IF srtti IS NOT BOUND.
      RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
        EXPORTING
          val = `The stored document holds no S-RTTI type description`.
    ENDIF.


    CALL METHOD srtti->(`GET_RTTI`)
      RECEIVING
        rtti = rtti_type.


    lo_datadescr ?= rtti_type.

    CREATE DATA result TYPE HANDLE lo_datadescr.

    ASSIGN result->* TO <variable>.
    CALL TRANSFORMATION id SOURCE XML iv_data RESULT dobj = <variable>.

  ENDMETHOD.

  METHOD csv_escape_cell.

    result = val.
    IF result NA |"\n\r| AND find( val = result
                                   sub = separator ) < 0.
      RETURN.
    ENDIF.
    result = replace( val  = result
                      sub  = `"`
                      with = `""`
                      occ  = 0 ).
    result = |"{ result }"|.

  ENDMETHOD.

  METHOD csv_split_rows.
    DATA lt_cells TYPE string_table.
    DATA lv_cell  TYPE string.
    " the cell was opened with a quote - an empty quoted cell is content
    DATA lv_was_quoted TYPE abap_bool.
    DATA lv_pos   TYPE i.
    DATA lv_next  TYPE string.
    " the next separator, CR and LF at or behind lv_pos, lv_len for none:
    " the text between two of them goes into the cell in one piece - one
    " concatenation per character made a long cell cost its length squared.
    " Each is searched again only when lv_pos has passed it
    DATA lv_next_sep TYPE i VALUE -1.
    DATA lv_next_cr  TYPE i VALUE -1.
    DATA lv_next_lf  TYPE i VALUE -1.

    DATA lv_len TYPE i.
    DATA lv_sep_len TYPE i.
      DATA lv_char TYPE string.
        DATA lv_end TYPE i.
    lv_len = strlen( val ).

    lv_sep_len = strlen( separator ).
    IF lv_sep_len = 0.
      RETURN.
    ENDIF.

    WHILE lv_pos < lv_len.


      lv_char = substring( val = val
                                 off = lv_pos
                                 len = 1 ).

      IF lv_char = `"` AND lv_cell IS INITIAL AND lv_was_quoted = abap_false.
        csv_read_quoted( EXPORTING val  = val
                         CHANGING  pos  = lv_pos
                                   cell = lv_cell ).
        lv_was_quoted = abap_true.
        CONTINUE.
      ENDIF.

      IF lv_next_sep < lv_pos.
        lv_next_sep = find( val = val
                            sub = separator
                            off = lv_pos ).
        IF lv_next_sep < 0.
          lv_next_sep = lv_len.
        ENDIF.
      ENDIF.
      IF lv_next_cr < lv_pos.
        lv_next_cr = find( val = val
                           sub = |\r|
                           off = lv_pos ).
        IF lv_next_cr < 0.
          lv_next_cr = lv_len.
        ENDIF.
      ENDIF.
      IF lv_next_lf < lv_pos.
        lv_next_lf = find( val = val
                           sub = |\n|
                           off = lv_pos ).
        IF lv_next_lf < 0.
          lv_next_lf = lv_len.
        ENDIF.
      ENDIF.

      IF lv_next_sep = lv_pos.
        INSERT lv_cell INTO TABLE lt_cells.
        CLEAR lv_cell.
        lv_was_quoted = abap_false.
        lv_pos = lv_pos + lv_sep_len.
        CONTINUE.
      ENDIF.

      IF lv_char <> |\n| AND lv_char <> |\r|.

        lv_end = nmin( val1 = lv_next_sep
                             val2 = nmin( val1 = lv_next_cr
                                          val2 = lv_next_lf ) ).
        lv_cell = lv_cell && substring( val = val
                                        off = lv_pos
                                        len = lv_end - lv_pos ).
        lv_pos = lv_end.
        CONTINUE.
      ENDIF.

      " the end of a row - CRLF is one line end. An empty row is left out
      lv_next = substring( val = val
                           off = lv_pos + 1
                           len = nmin( val1 = 1
                                       val2 = lv_len - lv_pos - 1 ) ).
      IF lv_char = |\r| AND lv_next = |\n|.
        lv_pos = lv_pos + 1.
      ENDIF.
      lv_pos = lv_pos + 1.
      IF lt_cells IS NOT INITIAL OR lv_cell IS NOT INITIAL OR lv_was_quoted = abap_true.
        INSERT lv_cell INTO TABLE lt_cells.
        INSERT lt_cells INTO TABLE result.
      ENDIF.
      CLEAR lt_cells.
      CLEAR lv_cell.
      lv_was_quoted = abap_false.

    ENDWHILE.

    IF lt_cells IS NOT INITIAL OR lv_cell IS NOT INITIAL OR lv_was_quoted = abap_true.
      INSERT lv_cell INTO TABLE lt_cells.
      INSERT lt_cells INTO TABLE result.
    ENDIF.
  ENDMETHOD.

  METHOD filter_option_negate.

    result = val.
    CASE result.
      WHEN `EQ`. result = `NE`.
      WHEN `NE`. result = `EQ`.
      WHEN `LT`. result = `GE`.
      WHEN `LE`. result = `GT`.
      WHEN `GT`. result = `LE`.
      WHEN `GE`. result = `LT`.
      WHEN `CP`. result = `NP`.
      WHEN `NP`. result = `CP`.
      WHEN `BT`. result = `NB`.
      WHEN `NB`. result = `BT`.
    ENDCASE.

  ENDMETHOD.

  METHOD filter_sql_quote.

    DATA temp137 TYPE string.
    temp137 = val.
    result = |'{ replace( val  = temp137
                          sub  = `'`
                          with = `''`
                          occ  = 0 ) }'|.

  ENDMETHOD.

  METHOD csv_read_quoted.

    " the text up to the next quote in one piece, not one concatenation
    " per character
    DATA lv_len TYPE i.
      DATA lv_quote TYPE i.
    lv_len = strlen( val ).
    pos = pos + 1.

    WHILE pos < lv_len.

      lv_quote = find( val = val
                             sub = `"`
                             off = pos ).
      " a quote that is never closed: the cell runs to the end of the text
      IF lv_quote < 0.
        cell = cell && substring( val = val
                                  off = pos ).
        pos = lv_len.
        RETURN.
      ENDIF.
      cell = cell && substring( val = val
                                off = pos
                                len = lv_quote - pos ).
      pos = lv_quote + 1.
      " a quote: doubled it is one quote of the text, alone it closes the cell
      IF pos >= lv_len OR substring( val = val
                                     off = pos
                                     len = 1 ) <> `"`.
        RETURN.
      ENDIF.
      cell = cell && `"`.
      pos = pos + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD csv_strip_bom.
        DATA temp138 TYPE xstring.
        DATA lv_bom TYPE string.

    " the UTF-8 decoding keeps the mark EF BB BF as the character U+FEFF in
    " front of the first column name. Built at run time from its bytes - a
    " literal U+FEFF in the source breaks the 7-bit rule and the downport.
    " Where the decoding drops it, it is empty
    result = val.
    TRY.

        temp138 = `EFBBBF`.

        lv_bom = conv_get_string_by_xstring( temp138 ).
        IF lv_bom IS NOT INITIAL AND find( val = result
                                           sub = lv_bom ) = 0.
          result = substring( val = result
                              off = strlen( lv_bom ) ).
        ENDIF.
      CATCH z2ui5_cx_utk_util_error ##NO_HANDLER.
        " no codepage API: the text cannot have come through one either
    ENDTRY.

  ENDMETHOD.

  METHOD csv_get_column_name.

    DATA lv_pos TYPE i.

    DATA lv_name TYPE string.
    DATA lv_len TYPE i.
      DATA lv_char TYPE string.
    lv_name = c_trim_upper( val ).

    lv_len = strlen( lv_name ).

    WHILE lv_pos < lv_len.

      lv_char = substring( val = lv_name
                                 off = lv_pos
                                 len = 1 ).
      IF lv_char CA `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_`.
        result = result && lv_char.
      ELSE.
        result = result && `_`.
      ENDIF.
      lv_pos = lv_pos + 1.
    ENDWHILE.

    IF result IS INITIAL.
      result = |COL{ index }|.
    ELSEIF result(1) CA `0123456789`.
      result = `C_` && result.
    ENDIF.
    IF strlen( result ) > 30.
      result = result(30).
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_rap_cause_value.

    " the name of an IF_ABAP_BEHV=>T_FAIL_CAUSE value to its base value;
    " -1 for a name this release does not know, which the text keeps
    " (the upper-case name in a variable first: the downport turns the
    " SWITCH into a CASE, whose operand takes no built-in function on 7.02)
    DATA lv_name TYPE string.
    DATA temp139 TYPE i.
    lv_name = to_upper( name ).

    CASE lv_name.
      WHEN `UNSPECIFIC`.
        temp139 = 0.
      WHEN `UNAUTHORIZED`.
        temp139 = 401.
      WHEN `NOT_FOUND`.
        temp139 = 404.
      WHEN `CONFLICT`.
        temp139 = 409.
      WHEN `LOCKED`.
        temp139 = 423.
      WHEN `DEPENDENCY`.
        temp139 = 424.
      WHEN `NOT_IMPLEMENTED`.
        temp139 = 501.
      WHEN `DISABLED`.
        temp139 = 4221.
      WHEN `READONLY`.
        temp139 = 4222.
      WHEN OTHERS.
        temp139 = -1.
    ENDCASE.
    result = temp139.

  ENDMETHOD.

  METHOD conv_get_string_by_xstring_cp.

    DATA conv          TYPE REF TO object.
    DATA conv_codepage TYPE c LENGTH 21.
    DATA conv_in_class TYPE c LENGTH 18.
    DATA lv_encoding   TYPE c LENGTH 20.
    DATA lx_first      TYPE REF TO cx_root.

    CLEAR result.
    invalid = abap_false.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_in
          EXPORTING
            codepage = codepage
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_IN~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_sy_conversion_codepage.
        " the API is there and the bytes are not valid in this code page -
        " the classic API would reject them too
        CLEAR result.
        invalid = abap_true.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate: capturing the cause IS the handling - it is chained into
        " UNSUPPORTED_CODEPAGE_API below if the classic API fails too. Falling
        " through is the point; the modern class is absent on older releases,
        " which is the whole reason both paths exist. A code page the modern
        " class does not know (CX_PARAMETER_INVALID_RANGE) falls through too
    ENDTRY.

    " The classic API. Guarded by its own TRY since 2026-09: it used to be the
    " BODY of the CATCH above, so when it failed too the dynamic-call
    " exception left this method raw. On a release that has neither class -
    " and in any runtime that is not an SAP system, where a dynamic
    " CALL METHOD resolves nothing - that reached the caller as
    " CX_SY_DYN_CALL_ILLEGAL_CLASS, which nothing here catches by name.
    " The view builder is one of those callers and builds its
    " control-character set through this method, so a missing codepage class
    " took down every view render with an exception that named a kernel
    " class rather than the framework.
    TRY.

        conv_in_class = `CL_ABAP_CONV_IN_CE`.
        lv_encoding = encoding.
        CALL METHOD (conv_in_class)=>create
          EXPORTING
            encoding = lv_encoding
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            input = val
          IMPORTING
            data  = result.

      CATCH cx_sy_conversion_codepage.
        CLEAR result.
        invalid = abap_true.

      CATCH cx_root.
        RAISE EXCEPTION TYPE z2ui5_cx_utk_util_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_IN_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD db_get_table_name.

    DATA lv_name TYPE string.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    lv_name = to_upper( condense( val ) ).
    " letters, digits, underscore and the namespace slash only - no blank,
    " so nothing after the name reaches the statement
    IF lv_name IS INITIAL OR lv_name CN `ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/`.
      RETURN.
    ENDIF.

    " type_not_found is a classic exception - see rtti_create_tab_by_name

    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_name
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF lo_type->kind <> cl_abap_typedescr=>kind_struct OR lo_type->is_ddic_type( ) = abap_false.
      RETURN.
    ENDIF.

    result = lv_name.

  ENDMETHOD.

  METHOD xml_srtti_check_classes.

    " asXML names the class of an object by the element that holds it, in an
    " ABAP class namespace (http://www.sap.com/abapxml/classes/global, or
    " .../class-pool/<pool> for a local class). Every such element must name
    " an S-RTTI class. Read in upper case and stricter than XML where unsure
    " - a refused document is a lost history entry, an accepted one would
    " create objects of the writer's choice
    CONSTANTS lc_class_ns TYPE string VALUE `HTTP://WWW.SAP.COM/ABAPXML/CLASSES/`.
    DATA lt_decl     TYPE match_result_tab.
    DATA lt_tag      TYPE match_result_tab.
    DATA lt_prefix   TYPE string_table.
    DATA ls_sub_pfx  TYPE submatch_result.
    DATA ls_sub_val  TYPE submatch_result.
    DATA lv_value    TYPE string.
    DATA lv_prefix   TYPE string.
    DATA lv_allowed  TYPE string.
    DATA lv_offset   TYPE i.
    DATA lv_ok       TYPE abap_bool.

    DATA lv_xml TYPE string.
    DATA lv_len TYPE i.
    DATA lo_srtti TYPE REF TO z2ui5_cl_utk_srt_type.
    DATA temp140 TYPE REF TO cl_abap_refdescr.
    DATA lo_srtti_ref LIKE temp140.
    DATA lv_core_class TYPE string.
    DATA temp141 TYPE string_table.
    DATA temp1 TYPE string.
    DATA lt_allowed LIKE temp141.
    DATA ls_decl LIKE LINE OF lt_decl.
      DATA temp2 TYPE string.
      DATA ls_tag LIKE LINE OF lt_tag.
    lv_xml = to_upper( val ).

    lv_len = strlen( lv_xml ).

    " a DTD can declare namespaces and entities the scan below does not see
    IF lv_xml CS `<!DOCTYPE` OR lv_xml CS `<!ENTITY`.
      RETURN.
    ENDIF.

    " the class name prefixes S-RTTI writes: this repository's own copy
    " (src/abap/00, z2ui5_cl_utk_srt_type, ..., vendored from
    " abap-util/mirror-srtti) - by type, so a namespace rename carries it,
    " and the name without TYPE is the prefix - and the original project


    temp140 ?= cl_abap_typedescr=>describe_by_data( lo_srtti ).

    lo_srtti_ref = temp140.

    lv_core_class = lo_srtti_ref->get_referenced_type( )->get_relative_name( ).

    CLEAR temp141.

    temp1 = substring( val = lv_core_class len = strlen( lv_core_class ) - strlen( `TYPE` ) ).
    INSERT temp1 INTO TABLE temp141.
    INSERT `ZCL_SRTTI_` INTO TABLE temp141.

    lt_allowed = temp141.

    " every namespace declaration, xmlns="..." or xmlns:p="..."
    FIND ALL OCCURRENCES OF REGEX `XMLNS(:[^\s=/>]*)?\s*=\s*("[^"]*"|'[^']*')`
         IN lv_xml RESULTS lt_decl.

    LOOP AT lt_decl INTO ls_decl.
      CLEAR: ls_sub_pfx, ls_sub_val.
      READ TABLE ls_decl-submatches INDEX 1 INTO ls_sub_pfx.
      READ TABLE ls_decl-submatches INDEX 2 INTO ls_sub_val.
      lv_value = condense( substring( val = lv_xml
                                      off = ls_sub_val-offset + 1
                                      len = ls_sub_val-length - 2 ) ).
      " a character reference could spell a class namespace unseen
      IF lv_value CS `&`.
        RETURN.
      ENDIF.
      IF find( val = lv_value sub = lc_class_ns ) <> 0.
        CONTINUE.
      ENDIF.
      " S-RTTI never makes a class namespace the default one
      IF ls_sub_pfx-offset < 0 OR ls_sub_pfx-length <= 1.
        RETURN.
      ENDIF.

      temp2 = substring( val = lv_xml off = ls_sub_pfx-offset + 1 len = ls_sub_pfx-length - 1 ).
      INSERT temp2 INTO TABLE lt_prefix.
    ENDLOOP.

    " every element in one of those namespaces names an S-RTTI class
    LOOP AT lt_prefix INTO lv_prefix.
      CLEAR lt_tag.
      FIND ALL OCCURRENCES OF |<{ lv_prefix }:| IN lv_xml RESULTS lt_tag.

      LOOP AT lt_tag INTO ls_tag.
        lv_offset = ls_tag-offset + ls_tag-length.
        lv_ok = abap_false.
        LOOP AT lt_allowed INTO lv_allowed.
          IF lv_offset + strlen( lv_allowed ) <= lv_len
              AND substring( val = lv_xml off = lv_offset len = strlen( lv_allowed ) ) = lv_allowed.
            lv_ok = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_ok = abap_false.
          RETURN.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

    result = abap_true.

  ENDMETHOD.


  METHOD rtti_get_ref_field.

    DATA lr_fields TYPE REF TO data.
    DATA lo_type   TYPE REF TO cl_abap_datadescr.
    DATA lv_ref    TYPE string.
    FIELD-SYMBOLS <fields>   TYPE STANDARD TABLE.
    FIELD-SYMBOLS <field>    TYPE any.
    FIELD-SYMBOLS <name>     TYPE any.
    FIELD-SYMBOLS <reffield> TYPE any.
    FIELD-SYMBOLS <datatype> TYPE any.
    FIELD-SYMBOLS <ref>      TYPE any.

    DATA lv_comp TYPE string.
        DATA lo_descr TYPE REF TO cl_abap_typedescr.
        DATA temp1 TYPE REF TO cl_abap_structdescr.
        DATA lo_struct LIKE temp1.
          DATA temp2 TYPE string.
          DATA temp3 TYPE string.
          DATA temp4 TYPE xsdboolean.
    lv_comp = to_upper( condense( comp ) ).

    TRY.

        lo_descr = cl_abap_typedescr=>describe_by_data( struc ).
        IF lo_descr->kind <> cl_abap_typedescr=>kind_struct OR lo_descr->is_ddic_type( ) = abap_false.
          RETURN.
        ENDIF.

        temp1 ?= lo_descr.

        lo_struct = temp1.

        " DDFIELDS is not released on ABAP Cloud - there the lookup raises
        " and the field has no reference field
        lo_type ?= cl_abap_typedescr=>describe_by_name( `DDFIELDS` ).
        CREATE DATA lr_fields TYPE HANDLE lo_type.
        ASSIGN lr_fields->* TO <fields>.

        CALL METHOD lo_struct->(`GET_DDIC_FIELD_LIST`)
          RECEIVING
            p_field_list = <fields>
          EXCEPTIONS
            not_found    = 1
            no_ddic_type = 2
            OTHERS       = 3.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        LOOP AT <fields> ASSIGNING <field>.
          UNASSIGN: <name>, <reffield>, <datatype>.
          ASSIGN COMPONENT `FIELDNAME` OF STRUCTURE <field> TO <name>.
          IF <name> IS NOT ASSIGNED.
            RETURN.
          ENDIF.

          temp2 = <name>.
          IF to_upper( condense( temp2 ) ) <> lv_comp.
            CONTINUE.
          ENDIF.

          ASSIGN COMPONENT `REFFIELD` OF STRUCTURE <field> TO <reffield>.
          ASSIGN COMPONENT `DATATYPE` OF STRUCTURE <field> TO <datatype>.
          IF <reffield> IS NOT ASSIGNED OR <datatype> IS NOT ASSIGNED.
            RETURN.
          ENDIF.
          IF <datatype> <> `CURR` AND <datatype> <> `QUAN`.
            RETURN.
          ENDIF.

          temp3 = <reffield>.
          lv_ref = to_upper( condense( temp3 ) ).
          IF lv_ref IS INITIAL.
            RETURN.
          ENDIF.
          " the DDIC may name a field of another table (T001-WAERS) - only
          " a field of the same row can be bound beside the amount
          ASSIGN COMPONENT lv_ref OF STRUCTURE struc TO <ref>.
          IF sy-subrc <> 0.
            RETURN.
          ENDIF.

          result-name     = lv_ref.

          temp4 = boolc( <datatype> = `CURR` ).
          result-currency = temp4.
          RETURN.
        ENDLOOP.

      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD ui5_binding_by_kind.

    DATA lv_currency TYPE abap_bool.
    DATA temp5 TYPE xsdboolean.
    DATA lv_unit TYPE abap_bool.
    DATA temp6 TYPE xsdboolean.
    DATA lv_type TYPE string.
    DATA lv_options TYPE string.
    temp5 = boolc( currency_path IS NOT INITIAL ).
    lv_currency = temp5.


    temp6 = boolc( lv_currency = abap_false AND unit_path IS NOT INITIAL ).
    lv_unit = temp6.


    lv_type = ui5_get_model_type( type_kind      = type_kind
                                        check_currency = lv_currency
                                        check_unit     = lv_unit ).
    IF lv_type IS INITIAL.
      result = |\{{ path }\}|.
      RETURN.
    ENDIF.


    lv_options = ui5_get_format_options( type_kind      = type_kind
                                               decimals       = decimals
                                               check_currency = lv_currency
                                               check_unit     = lv_unit ).

    IF lv_currency = abap_true.
      result = |\{parts: [\{path: '{ path }'\}, \{path: '{ currency_path }'\}], type: '{ lv_type }', formatOptions: { lv_options }\}|.
    ELSEIF lv_unit = abap_true.
      result = |\{parts: [\{path: '{ path }'\}, \{path: '{ unit_path }'\}], type: '{ lv_type }', formatOptions: { lv_options }\}|.
    ELSE.
      result = |\{path: '{ path }', type: '{ lv_type }', formatOptions: { lv_options }\}|.
    ENDIF.

  ENDMETHOD.

  METHOD ui5_binding_typed.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    DATA temp4 TYPE REF TO cl_abap_elemdescr.
    DATA lo_elem LIKE temp4.
    lo_descr = cl_abap_typedescr=>describe_by_data( val ).
    " a TIMESTAMP / TIMESTAMPL is a packed number here and an ISO text in
    " the model - a FloatType would refuse to parse it
    IF lo_descr->kind <> cl_abap_typedescr=>kind_elem
        OR lo_descr->absolute_name = `\TYPE=TIMESTAMP`
        OR lo_descr->absolute_name = `\TYPE=TIMESTAMPL`.
      result = |\{{ path }\}|.
      RETURN.
    ENDIF.


    temp4 ?= lo_descr.

    lo_elem = temp4.
    result = ui5_binding_by_kind( path          = path
                                  type_kind     = lo_descr->type_kind
                                  decimals      = lo_elem->decimals
                                  currency_path = currency_path
                                  unit_path     = unit_path ).

  ENDMETHOD.

  METHOD ui5_binding_typed_comp.

    DATA lv_currency TYPE string.
    DATA lv_unit     TYPE string.
    FIELD-SYMBOLS <val> TYPE any.

    DATA lv_comp TYPE string.
    DATA ls_ref TYPE z2ui5_cl_utk_util_context=>ty_s_ref_field.
    lv_comp = to_upper( condense( comp ) ).
    ASSIGN COMPONENT lv_comp OF STRUCTURE struc TO <val>.
    IF sy-subrc <> 0.
      result = |\{{ lv_comp }\}|.
      RETURN.
    ENDIF.


    ls_ref = rtti_get_ref_field( struc = struc
                                       comp  = lv_comp ).
    IF ls_ref-currency = abap_true.
      lv_currency = ls_ref-name.
    ELSE.
      lv_unit = ls_ref-name.
    ENDIF.

    result = ui5_binding_typed( path          = lv_comp
                                val           = <val>
                                currency_path = lv_currency
                                unit_path     = lv_unit ).

  ENDMETHOD.

  METHOD ui5_get_format_options.

    IF check_currency = abap_true OR check_unit = abap_true.
      " the digits come with the currency or the unit (CLDR), the code is
      " a column or a field of its own
      result = `{showMeasure: false}`.
      RETURN.
    ENDIF.

    CASE ui5_get_model_type( type_kind ).
      WHEN `DateType`.
        result = `{source: {pattern: 'yyyy-MM-dd'}}`.
      WHEN `TimeType`.
        result = `{source: {pattern: 'HH:mm:ss'}}`.
      WHEN `IntType`.
        result = `{groupingEnabled: true}`.
      WHEN `FloatType`.
        IF type_kind = cl_abap_typedescr=>typekind_packed.
          result = |\{minFractionDigits: { decimals }, maxFractionDigits: { decimals }, groupingEnabled: true\}|.
        ELSE.
          result = `{groupingEnabled: true}`.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD ui5_get_model_type.

    IF check_currency = abap_true.
      result = `CurrType`.
      RETURN.
    ENDIF.
    IF check_unit = abap_true.
      result = `UnitType`.
      RETURN.
    ENDIF.

    CASE type_kind.
      WHEN cl_abap_typedescr=>typekind_date.
        result = `DateType`.
      WHEN cl_abap_typedescr=>typekind_time.
        result = `TimeType`.
      WHEN cl_abap_typedescr=>typekind_int
          OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2
          OR `8`.
        " `8`: typekind_int8, a constant lower releases do not have
        result = `IntType`.
      WHEN cl_abap_typedescr=>typekind_packed
          OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34.
        result = `FloatType`.
    ENDCASE.

  ENDMETHOD.

  METHOD ui5_get_type_require.

    result = `{DateType: 'sap/ui/model/type/Date', TimeType: 'sap/ui/model/type/Time', `
          && `FloatType: 'sap/ui/model/type/Float', IntType: 'sap/ui/model/type/Integer', `
          && `CurrType: 'sap/ui/model/type/Currency', UnitType: 'sap/ui/model/type/Unit'}`.

  ENDMETHOD.

ENDCLASS.
