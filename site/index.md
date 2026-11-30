---
layout: home

hero:
  name: "ui-toolkit"
  text: "Popups, layouts and select-options for abap2UI5 apps."
  image:
    src: /logo.svg
    alt: abap2UI5 addons
  actions:
    - theme: brand
      text: Get started
      link: /guide
    - theme: alt
      text: GitHub
      link: https://github.com/abap2UI5-addons/ui-toolkit
    - theme: alt
      text: All addons
      link: https://abap2ui5-addons.github.io/

features:
  - title: "Popups: confirm, decide, inform, select, input, get values, file upload and download, value and search help, transport request, and more"
  - title: "check_confirmed( ), value( ) and value_string( ) on every popup"
  - title: "Tables and forms users lay out themselves, saved as layout variants"
  - title: "Generic mode: hide, reorder and relabel the controls of any view by id"
  - title: "Select-options for every field of a table, inline or as a filter popup, with selection variants"
  - title: "Installs next to layout-management, popups and range-filter - and takes the saved layouts of layout-management over once"
---

## What it does

ui-toolkit is the set of building blocks most abap2UI5 apps need. The popups (`z2ui5_cl_utk_pop_*`) confirm, choose, ask for input, upload and download files, show tables, texts, PDFs and messages, and offer value help, search help and the transport request - each reads back through `check_confirmed( )`, `value( )` and `value_string( )`. The layouts (`z2ui5_cl_utk_layo_*`) render an internal table or a structure as a table or a simple form whose columns the user arranges and saves as a variant. The select-options (`z2ui5_cl_utk_var_filter`) build one select-option per field of a table or your data and save the selection as a variant.

ui-toolkit is the successor of layout-management, popups and range-filter: every object has a name of its own, so it installs next to them.

## Requirements

- abap2UI5
- ABAP Cloud (S/4 Public Cloud, BTP ABAP Environment), S/4 Private Cloud or On-Premise, or NetWeaver 7.50 or higher
- NetWeaver 7.02 - 7.40 with the downported branch 702

## Installation

With [abapGit](https://abapgit.org), from [the repository](https://github.com/abap2UI5-addons/ui-toolkit):

- Install abap2UI5, then this repository from the branch that fits your system
- Branch main for ABAP Cloud, S/4HANA and NetWeaver 7.50 or higher; branch 702 for NetWeaver 7.02 - 7.40
- Start a sample like any abap2UI5 app, e.g. ?app_start=z2ui5_cl_utk_app_smp_05

The [Guide](/guide) has every step.

## A first app

```abap
" a popup - and its result once it returned
client->nav_app_call( z2ui5_cl_utk_pop_confirm=>factory( i_question_text = `Delete the entry?` ) ).
...
IF client->check_on_nav_back( ).
  IF CAST z2ui5_cl_utk_pop_confirm( client->get_app_prev( ) )->check_confirmed( ) = abap_true.
    " delete
  ENDIF.
ENDIF.
```

## Links

- [abap2UI5](https://github.com/abap2UI5/abap2UI5)
- [The repository](https://github.com/abap2UI5-addons/ui-toolkit) - issues and pull requests welcome
