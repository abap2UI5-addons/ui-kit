"! Run in background: start a report as a background job - at once, at a
"! date and time, once or again and again - as SAP GUI offers it with
"! "Execute in Background".
"!   client->nav_app_call( z2ui5_cl_utk_pop_job=>factory( i_report  = `ZMY_REPORT`
"!                                                       i_variant = `DEFAULT` ) ).
"! The job is scheduled through z2ui5_cl_utk_util_context=>job_submit as
"! the current user. Standard ABAP: the report with its variant (JOB_OPEN,
"! JOB_SUBMIT, JOB_CLOSE). ABAP Cloud has no reports to submit - there the
"! popup schedules an application job of a job template:
"!   client->nav_app_call( z2ui5_cl_utk_pop_job=>factory(
"!       i_report   = `ZMY_REPORT`              " Standard ABAP
"!       i_template = `ZMY_JOB_TEMPLATE`        " ABAP Cloud
"!       i_job_text = `Recalculate the stock`
"!       i_params   = VALUE #( ( name = `P_PLANT` t_range = VALUE #( ( low = `1000` ) ) ) ) ) ).
"! An application job repeats daily or weekly only, so the popup offers
"! nothing else there. ABAP Cloud has no API that lists jobs: the popup
"! remembers every job it schedules for its user, on either platform -
"! history_read( ) has them, history_drop( ) forgets one.
CLASS z2ui5_cl_utk_pop_job DEFINITION PUBLIC.

  PUBLIC SECTION.
    " abap2ui5lint-disable unbound-public-attribute -- a popup's attributes are its interface to the app that called it, which reads them once the popup returns
    INTERFACES z2ui5_if_app.
    " check_confirmed( ) - the job was scheduled; value( ) - REF TO
    " z2ui5_cl_utk_util_context=>ty_s_job, its name and count (ms_job);
    " value_string( ) - the job name
    "! abap_true when the job was scheduled
    METHODS check_confirmed
      RETURNING
        VALUE(result) TYPE abap_bool.
    "! a reference to the job scheduled, z2ui5_cl_utk_util_context=>ty_s_job
    METHODS value
      RETURNING
        VALUE(result) TYPE REF TO data.
    "! the job name
    METHODS value_string
      RETURNING
        VALUE(result) TYPE string.

    CONSTANTS:
      BEGIN OF cs_event,
        schedule TYPE string VALUE `JOB_SCHEDULE`,
        change   TYPE string VALUE `JOB_CHANGE`,
        cancel   TYPE string VALUE `JOB_CANCEL`,
      END OF cs_event.

    CONSTANTS:
      BEGIN OF cs_start,
        now TYPE string VALUE `NOW`,
        at  TYPE string VALUE `AT`,
      END OF cs_start.

    CONSTANTS:
      BEGIN OF cs_period,
        none    TYPE string VALUE ``,
        hourly  TYPE string VALUE `HOURLY`,
        daily   TYPE string VALUE `DAILY`,
        weekly  TYPE string VALUE `WEEKLY`,
        monthly TYPE string VALUE `MONTHLY`,
      END OF cs_period.

    TYPES:
      "! an entry of a list box of the popup
      BEGIN OF ty_s_item,
        key  TYPE string,
        text TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH EMPTY KEY.

    TYPES:
      "! a job the popup scheduled and remembers - what lists the jobs on
      "! ABAP Cloud, where no API does. jobname and jobcount are the key
      "! z2ui5_cl_utk_util_context=&gt;job_get_status and job_cancel take
      BEGIN OF ty_s_history,
        jobname      TYPE string,
        jobcount     TYPE string,
        "! the job template of an application job
        template     TYPE string,
        "! the report of a Standard ABAP job - empty for an application job
        report       TYPE string,
        job_text     TYPE string,
        uname        TYPE string,
        "! when it was scheduled, UTC
        scheduled_at TYPE timestamp,
        "! one of cs_period
        period       TYPE string,
      END OF ty_s_history.
    TYPES ty_t_history TYPE STANDARD TABLE OF ty_s_history WITH EMPTY KEY.

    "! the jobs remembered per user at most - the oldest go
    CONSTANTS cv_history_max TYPE i VALUE 200.

    "! @parameter i_report   | Standard ABAP: the report to run
    "! @parameter i_variant  | Standard ABAP: its variant
    "! @parameter i_job_name | Standard ABAP: the job name the popup proposes - empty: the report
    "! @parameter i_template | ABAP Cloud: the job template of the application job. Without it
    "!                         the popup cannot schedule there and says so
    "! @parameter i_job_text | ABAP Cloud: the description the popup proposes - empty: the template
    "! @parameter i_params   | ABAP Cloud: the values of the parameters of the template
    CLASS-METHODS factory
      IMPORTING
        i_report        TYPE clike  OPTIONAL
        i_variant       TYPE clike  OPTIONAL
        i_job_name      TYPE clike  OPTIONAL
        i_title         TYPE string DEFAULT `Execute in Background`
        i_template      TYPE clike  OPTIONAL
        i_job_text      TYPE clike  OPTIONAL
        i_params        TYPE z2ui5_cl_utk_util_context=>ty_t_job_param OPTIONAL
          PREFERRED PARAMETER i_report
      RETURNING
        VALUE(r_result) TYPE REF TO z2ui5_cl_utk_pop_job.

    "! the periods a job can repeat in - on ABAP Cloud once, daily and
    "! weekly, on Standard ABAP hourly and monthly as well
    CLASS-METHODS periods
      IMPORTING
        cloud         TYPE abap_bool
      RETURNING
        VALUE(result) TYPE ty_t_item.

    "! The jobs the popup scheduled for the current user, the newest first -
    "! cv_history_max at most. A job stays in the list when it is finished
    "! or deleted, until history_drop( ) or newer ones push it out.
    CLASS-METHODS history_read
      RETURNING
        VALUE(result) TYPE ty_t_history.

    "! forgets a job of the current user's list - the job itself is not
    "! touched (z2ui5_cl_utk_util_context=&gt;job_cancel cancels it)
    CLASS-METHODS history_drop
      IMPORTING
        jobname  TYPE clike
        jobcount TYPE clike.

    "! entry in front of history: an entry of the same job is replaced, the
    "! list cut to max entries - without the database
    CLASS-METHODS history_insert
      IMPORTING
        entry   TYPE ty_s_history
        max     TYPE i DEFAULT cv_history_max
      CHANGING
        history TYPE ty_t_history.

    "! history without the job - without the database
    CLASS-METHODS history_remove
      IMPORTING
        jobname  TYPE clike
        jobcount TYPE clike
      CHANGING
        history  TYPE ty_t_history.

    "! what the user chooses
    DATA mv_job_name TYPE string.
    "! ABAP Cloud: the description of the application job
    DATA mv_job_text TYPE string.
    DATA mv_start    TYPE string.
    "! the start date and time as the pickers bind them: yyyyMMdd, HHmmss
    DATA mv_date     TYPE string.
    DATA mv_time     TYPE string.
    DATA mv_period   TYPE string.
    "! the job scheduled
    DATA ms_job      TYPE z2ui5_cl_utk_util_context=>ty_s_job.
    "! a message above the fields, and its sap.ui.core.MessageType
    DATA mv_info      TYPE string.
    DATA mv_info_type TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO z2ui5_if_client.
    DATA title    TYPE string.
    DATA report   TYPE string.
    DATA variant  TYPE string.
    DATA template TYPE string.
    DATA mt_param TYPE z2ui5_cl_utk_util_context=>ty_t_job_param.
    DATA mv_cloud TYPE abap_bool.

    "! the handle the list of a user is kept under in the key/value store
    CONSTANTS cv_history_handle TYPE string VALUE `UTK_POP_JOB_HISTORY`.

    METHODS display.
    METHODS on_schedule.

    "! mv_info for a system the popup cannot schedule on as it was called
    METHODS check_platform.

    "! the job just scheduled into the list of the user
    METHODS history_save.

    CLASS-METHODS history_write
      IMPORTING
        history TYPE ty_t_history.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_utk_pop_job IMPLEMENTATION.

  METHOD factory.

    CREATE OBJECT r_result.
    r_result->title       = i_title.
    r_result->report      = to_upper( i_report ).
    r_result->variant     = i_variant.
    r_result->mv_job_name = i_job_name.
    IF r_result->mv_job_name IS INITIAL.
      r_result->mv_job_name = r_result->report.
    ENDIF.
    r_result->mv_start = cs_start-now.
    r_result->mv_date  = sy-datum.
    r_result->mv_time  = sy-uzeit.
    r_result->template    = to_upper( i_template ).
    r_result->mt_param    = i_params.
    r_result->mv_job_text = i_job_text.
    IF r_result->mv_job_text IS INITIAL.
      r_result->mv_job_text = r_result->template.
    ENDIF.
    r_result->mv_cloud = z2ui5_cl_utk_util_context=>check_abap_cloud( ).
    r_result->check_platform( ).

  ENDMETHOD.

  METHOD check_platform.

    CLEAR mv_info.
    IF mv_cloud = abap_true AND template IS INITIAL.
      mv_info      = `On ABAP Cloud a job is an application job of a job template - none was handed over.`.
      mv_info_type = `Information`.
    ELSEIF mv_cloud = abap_false AND report IS INITIAL.
      mv_info      = `No report was handed over.`.
      mv_info_type = `Information`.
    ENDIF.

  ENDMETHOD.

  METHOD periods.

    DATA ls_item TYPE ty_s_item.

    ls_item-key  = cs_period-none.
    ls_item-text = `Once`.
    INSERT ls_item INTO TABLE result.
    IF cloud = abap_false.
      ls_item-key  = cs_period-hourly.
      ls_item-text = `Every hour`.
      INSERT ls_item INTO TABLE result.
    ENDIF.
    ls_item-key  = cs_period-daily.
    ls_item-text = `Every day`.
    INSERT ls_item INTO TABLE result.
    ls_item-key  = cs_period-weekly.
    ls_item-text = `Every week`.
    INSERT ls_item INTO TABLE result.
    IF cloud = abap_false.
      ls_item-key  = cs_period-monthly.
      ls_item-text = `Every month`.
      INSERT ls_item INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD history_insert.

    DATA lv_lines TYPE i.

    history_remove( EXPORTING jobname  = entry-jobname
                              jobcount = entry-jobcount
                    CHANGING  history  = history ).
    INSERT entry INTO history INDEX 1.
    lv_lines = lines( history ).
    IF max > 0 AND lv_lines > max.
      DELETE history FROM max + 1.
    ENDIF.

  ENDMETHOD.

  METHOD history_remove.

    DATA lv_jobname  TYPE string.
    DATA lv_jobcount TYPE string.

    lv_jobname  = jobname.
    lv_jobcount = jobcount.
    DELETE history WHERE jobname = lv_jobname AND jobcount = lv_jobcount.

  ENDMETHOD.

  METHOD history_read.

    " no row yet: the store raises - an empty list
    TRY.
        z2ui5_cl_utk_util_db=>load_by_handle( EXPORTING uname  = sy-uname
                                                        handle = cv_history_handle
                                              IMPORTING result = result ).
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD history_write.

    z2ui5_cl_utk_util_db=>save( uname  = sy-uname
                                handle = cv_history_handle
                                data   = history ).

  ENDMETHOD.

  METHOD history_drop.

    DATA lt_history TYPE ty_t_history.
    DATA lv_lines   TYPE i.

    lt_history = history_read( ).
    lv_lines = lines( lt_history ).
    history_remove( EXPORTING jobname  = jobname
                              jobcount = jobcount
                    CHANGING  history  = lt_history ).
    IF lines( lt_history ) <> lv_lines.
      history_write( lt_history ).
    ENDIF.

  ENDMETHOD.

  METHOD history_save.

    DATA lt_history TYPE ty_t_history.
    DATA ls_entry   TYPE ty_s_history.

    ls_entry-jobname      = ms_job-jobname.
    ls_entry-jobcount     = ms_job-jobcount.
    IF mv_cloud = abap_true.
      ls_entry-template = template.
      ls_entry-job_text = mv_job_text.
    ELSE.
      ls_entry-report = report.
    ENDIF.
    ls_entry-uname        = sy-uname.
    ls_entry-scheduled_at = z2ui5_cl_utk_util_context=>time_get_timestamp( ).
    ls_entry-period       = mv_period.

    lt_history = history_read( ).
    history_insert( EXPORTING entry   = ls_entry
                    CHANGING  history = lt_history ).
    history_write( lt_history ).

  ENDMETHOD.

  METHOD on_schedule.

    DATA lv_date   TYPE d.
    DATA lv_time   TYPE t.
    DATA lx_error  TYPE REF TO cx_root.
    DATA lv_hours  TYPE i.
    DATA lv_days   TYPE i.
    DATA lv_weeks  TYPE i.
    DATA lv_months TYPE i.

    DATA lt_period TYPE ty_t_item.

    check_platform( ).
    IF mv_info IS NOT INITIAL.
      RETURN.
    ENDIF.
    IF mv_cloud = abap_false AND mv_job_name IS INITIAL.
      mv_info      = `Enter a job name.`.
      mv_info_type = `Warning`.
      RETURN.
    ENDIF.
    " the period comes from the browser - only one the system can run
    lt_period = periods( mv_cloud ).
    READ TABLE lt_period WITH KEY key = mv_period TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      mv_info      = `Choose how often the job repeats.`.
      mv_info_type = `Warning`.
      RETURN.
    ENDIF.

    IF mv_start = cs_start-at.
      lv_date = mv_date.
      lv_time = mv_time.
      IF lv_date IS INITIAL.
        mv_info      = `Enter the start date.`.
        mv_info_type = `Warning`.
        RETURN.
      ENDIF.
    ENDIF.
    CASE mv_period.
      WHEN cs_period-hourly.
        lv_hours = 1.
      WHEN cs_period-daily.
        lv_days = 1.
      WHEN cs_period-weekly.
        lv_weeks = 1.
      WHEN cs_period-monthly.
        lv_months = 1.
    ENDCASE.

    TRY.
        ms_job = z2ui5_cl_utk_util_context=>job_submit( report          = report
                                                        variant         = variant
                                                        job_name        = mv_job_name
                                                        start_immediate = xsdbool( mv_start = cs_start-now )
                                                        start_date      = lv_date
                                                        start_time      = lv_time
                                                        period_hours    = lv_hours
                                                        period_days     = lv_days
                                                        period_weeks    = lv_weeks
                                                        period_months   = lv_months
                                                        template        = template
                                                        job_text        = mv_job_text
                                                        t_param         = mt_param ).
      CATCH cx_root INTO lx_error.
        CLEAR ms_job.
        mv_info      = lx_error->get_text( ).
        mv_info_type = `Error`.
        RETURN.
    ENDTRY.

    " ABAP Cloud lists no jobs - remember this one. The job is scheduled
    " whether that works or not; the save commits, which an application
    " job needs to start
    IF ms_job-jobcount IS NOT INITIAL.
      TRY.
          history_save( ).
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDIF.

  ENDMETHOD.

  METHOD z2ui5_if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      display( ).
      RETURN.
    ENDIF.

    CASE client->get( )-event.
      WHEN cs_event-change.
        display( ).
      WHEN cs_event-schedule.
        on_schedule( ).
        IF ms_job-jobcount IS NOT INITIAL.
          client->popup_destroy( ).
          client->nav_app_leave( ).
        ELSE.
          display( ).
        ENDIF.
      WHEN cs_event-cancel.
        client->popup_destroy( ).
        client->nav_app_leave( ).
    ENDCASE.

  ENDMETHOD.

  METHOD display.

    DATA popup  TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA dialog TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA form   TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA items  TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA lt_period TYPE ty_t_item.
    DATA ls_period TYPE ty_s_item.
    DATA lv_can    TYPE abap_bool.

    " nothing to schedule: no template on ABAP Cloud, no report elsewhere
    lv_can = xsdbool( ( mv_cloud = abap_true AND template IS NOT INITIAL )
                   OR ( mv_cloud = abap_false AND report IS NOT INITIAL ) ).

    popup = z2ui5_cl_ui5_view_builder=>factory(
        )->ele( n = `FragmentDefinition` ns = `core`
            )->a( n = `xmlns`      v = `sap.m`
            )->a( n = `xmlns:core` v = `sap.ui.core` ).

    dialog = popup->ele( `Dialog`
        )->a( n = `title`        t = title
        )->a( n = `icon`         v = `sap-icon://lateness`
        )->a( n = `contentWidth` v = `30rem`
        )->a( n = `afterClose`   v = client->_event( cs_event-cancel ) ).

    form = dialog->ele( `content`
        )->ele( `VBox`
            )->a( n = `class` v = `sapUiSmallMargin` ).

    IF mv_info IS NOT INITIAL.
      form->tag( `MessageStrip`
          )->a( n = `text`     t = mv_info
          )->a( n = `type`     v = mv_info_type
          )->a( n = `showIcon` v = `true`
          )->a( n = `class`    v = `sapUiSmallMarginBottom` ).
    ENDIF.

    IF mv_cloud = abap_true.
      form->tag( `Label`
              )->a( n = `text` v = `Job template`
          )->tag( `Text`
              )->a( n = `text` t = template
          )->tag( `Label`
              )->a( n = `text` v = `Description`
          )->tag( `Input`
              )->a( n = `value`     v = client->_bind( mv_job_text )
              )->a( n = `maxLength` v = `120` ).
    ELSE.
      form->tag( `Label`
              )->a( n = `text` v = `Report`
          )->tag( `Text`
              )->a( n = `text` t = COND string( WHEN variant IS INITIAL THEN report ELSE |{ report } / { variant }| )
          )->tag( `Label`
              )->a( n = `text`     v = `Job name`
              )->a( n = `required` v = `true`
          )->tag( `Input`
              )->a( n = `value`     v = client->_bind( mv_job_name )
              )->a( n = `maxLength` v = `32` ).
    ENDIF.

    form->tag( `Label`
            )->a( n = `text` v = `Start`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey`     v = client->_bind( mv_start )
            )->a( n = `selectionChange` v = client->_event( cs_event-change )
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_start-now
                    )->a( n = `text` v = `Immediately`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`  v = cs_start-at
                    )->a( n = `text` v = `Date/Time` ).

    IF mv_start = cs_start-at.
      form->tag( `DatePicker`
              )->a( n = `value`       v = client->_bind( mv_date )
              )->a( n = `valueFormat` v = `yyyyMMdd`
          )->tag( `TimePicker`
              )->a( n = `value`       v = client->_bind( mv_time )
              )->a( n = `valueFormat` v = `HHmmss` ).
    ENDIF.

    items = form->tag( `Label`
            )->a( n = `text` v = `Repeat`
        )->ele( `Select`
            )->a( n = `selectedKey` v = client->_bind( mv_period )
            )->ele( `items` ).
    lt_period = periods( mv_cloud ).
    LOOP AT lt_period INTO ls_period.
      items->tag( n = `Item` ns = `core`
          )->a( n = `key`  t = ls_period-key
          )->a( n = `text` t = ls_period-text ).
    ENDLOOP.

    dialog->ele( `buttons`
        )->tag( `Button`
            )->a( n = `text`  v = `Cancel`
            )->a( n = `press` v = client->_event( cs_event-cancel )
        )->tag( `Button`
            )->a( n = `text`    v = `Schedule`
            )->a( n = `type`    v = `Emphasized`
            )->a( n = `enabled` b = lv_can
            )->a( n = `press`   v = client->_event( cs_event-schedule ) ).

    client->popup_display( popup->stringify( ) ).

  ENDMETHOD.

  METHOD check_confirmed.

    result = xsdbool( ms_job-jobcount IS NOT INITIAL ).

  ENDMETHOD.

  METHOD value.

    GET REFERENCE OF ms_job INTO result.

  ENDMETHOD.

  METHOD value_string.

    result = ms_job-jobname.

  ENDMETHOD.

ENDCLASS.
