"! Sample: the start page of the popup samples - every popup of the
"! toolkit, one click away. Opens the sample app of the chosen popup.
CLASS z2ui5_cl_utk_app_smp_100 DEFINITION PUBLIC.

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    TYPES:
      BEGIN OF ty_s_sample,
        key  TYPE string,
        text TYPE string,
        info TYPE string,
      END OF ty_s_sample.
    TYPES ty_t_sample TYPE STANDARD TABLE OF ty_s_sample WITH DEFAULT KEY.

    DATA mt_sample TYPE ty_t_sample.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_utk_app_smp_100 IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      mt_sample = VALUE #(
                         ( key = `101` text = `Value Help` info = `pop_val_help` )
                         ( key = `102` text = `Search Help` info = `pop_shlp` )
                         ( key = `103` text = `Image Edit` info = `pop_img_edit` )
                         ( key = `104` text = `HTML` info = `pop_html` )
                         ( key = `105` text = `To Confirm` info = `pop_confirm` )
                         ( key = `106` text = `To Inform` info = `pop_inform` )
                         ( key = `107` text = `To Select` info = `pop_select, pop_table` )
                         ( key = `108` text = `Messages` info = `pop_error, pop_messages` )
                         ( key = `109` text = `Textedit` info = `pop_textedit` )
                         ( key = `110` text = `Input Value` info = `pop_input` )
                         ( key = `111` text = `File Upload` info = `pop_file_ul` )
                         ( key = `112` text = `PDF` info = `pop_pdf` )
                         ( key = `113` text = `PDF Multi Page` info = `pop_pdf` )
                         ( key = `115` text = `Table` info = `pop_table` )
                         ( key = `116` text = `File Download` info = `pop_file_dl` )
                         ( key = `117` text = `To Select With Event` info = `pop_select, pop_table` )
                         ( key = `118` text = `Demo Output` info = `pop_demo_out` )
                         ( key = `120` text = `Search help by name with prefilled fields` info = `pop_shlp` )
                         ( key = `122` text = `Calculator` info = `pop_calc` )
                         ( key = `123` text = `Data Element Search` info = `pop_dtelsrch` )
                         ( key = `124` text = `Message Search` info = `pop_msg_srch` )
                         ( key = `125` text = `Message popover` info = `pop_popover` )
                         ( key = `126` text = `Attachments` info = `pop_attach` )
                         ( key = `127` text = `Chat` info = `pop_chat` )
                         ( key = `128` text = `Show Data` info = `pop_data` )
                         ( key = `129` text = `To Decide` info = `pop_decide` )
                         ( key = `130` text = `Execute in Background` info = `pop_job` )
                         ( key = `131` text = `Application Log` info = `pop_log` )
                         ( key = `132` text = `Send as Mail` info = `pop_mail` )
                         ( key = `133` text = `Choose a Month` info = `pop_month` )
                         ( key = `134` text = `Print Parameters` info = `pop_print` )
                         ( key = `135` text = `Select-Options` info = `pop_range` )
                         ( key = `136` text = `Transport Request` info = `pop_show_tr` )
                         ( key = `137` text = `Get Values` info = `pop_values` )
                         ( key = `207` text = `Popup Multi Select with Layout` info = `layo_pop_sel` )
                         ( key = `302` text = `Filter popup` info = `pop_filter` ) ).
      view_display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
      RETURN.
    ENDIF.

    on_event( ).

  ENDMETHOD.


  METHOD on_event.

    DATA lt_arg TYPE string_table.
    DATA lo_app TYPE REF TO z2ui5_if_app.

    IF client->check_on_event( `OPEN` ) IS INITIAL.
      RETURN.
    ENDIF.

    lt_arg = client->get( )-t_event_arg.
    IF lt_arg IS INITIAL.
      RETURN.
    ENDIF.

    " the key comes from the browser - only a sample of the list is started
    CASE lt_arg[ 1 ].
      WHEN `101`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_101.
      WHEN `102`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_102.
      WHEN `103`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_103.
      WHEN `104`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_104.
      WHEN `105`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_105.
      WHEN `106`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_106.
      WHEN `107`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_107.
      WHEN `108`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_108.
      WHEN `109`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_109.
      WHEN `110`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_110.
      WHEN `111`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_111.
      WHEN `112`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_112.
      WHEN `113`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_113.
      WHEN `115`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_115.
      WHEN `116`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_116.
      WHEN `117`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_117.
      WHEN `118`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_118.
      WHEN `120`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_120.
      WHEN `122`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_122.
      WHEN `123`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_123.
      WHEN `124`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_124.
      WHEN `125`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_125.
      WHEN `126`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_126.
      WHEN `127`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_127.
      WHEN `128`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_128.
      WHEN `129`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_129.
      WHEN `130`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_130.
      WHEN `131`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_131.
      WHEN `132`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_132.
      WHEN `133`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_133.
      WHEN `134`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_134.
      WHEN `135`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_135.
      WHEN `136`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_136.
      WHEN `137`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_137.
      WHEN `207`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_207.
      WHEN `302`.
        CREATE OBJECT lo_app TYPE z2ui5_cl_utk_app_smp_302.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    client->nav_app_call( lo_app ).

  ENDMETHOD.


  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.

    view = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `View` ns = `mvc`
            )->a( n = `xmlns`        v = `sap.m`
            )->a( n = `xmlns:mvc`    v = `sap.ui.core.mvc`
            )->a( n = `displayBlock` v = `true`
            )->a( n = `height`       v = `100%` ).

    view->ele( `Shell`
        )->ele( `Page`
            )->a( n = `title`          v = `abap2UI5 - Popup Samples`
            )->a( n = `navButtonPress` v = client->_event_nav_app_leave( )
            )->a( n = `showNavButton`  b = client->check_app_prev_stack( )
            )->ele( `List`
                )->a( n = `headerText` v = `Choose a popup`
                )->a( n = `items`      v = client->_bind( mt_sample )
                )->tag( `StandardListItem`
                    )->a( n = `title`       v = `{TEXT}`
                    )->a( n = `description` v = `{INFO}`
                    )->a( n = `info`        v = `{KEY}`
                    )->a( n = `type`        v = `Navigation`
                    )->a( n = `press`       v = client->_event( val = `OPEN`
                                                                arg = `${KEY}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
