# AGENTS.md — AI Assistant Guide for abap2UI5 ui-kit

> This file follows the cross-tool AGENTS.md convention and is the single
> agent instruction file of this repository — `CLAUDE.md` only points here.

## Project Overview

The building blocks most [abap2UI5](https://github.com/abap2UI5/abap2UI5)
apps need: popups, tables and forms users lay out themselves with layout
variants, and select-options with selection variants. ui-kit is the
successor of the addons layout-management, popups and range-filter
(2026-11), which stay as they are: every object here has a name of its own,
so both install side by side and an app switches when it is ready.

**Language:** English — all code, comments, commit messages, PRs, issues and
documentation must be in English.

## Naming

Every object is `z2ui5_<type>_gui_<area>_<name>`, the area the package it
lives in:

| Area | Package | Objects |
|---|---|---|
| `pop` | `src/pop/` | the popups (`z2ui5_cl_gui_pop_*`), the result interface `z2ui5_if_gui_pop_result` (every popup implements it) and the embedding interface `z2ui5_if_gui_pop_embed` |
| `layo` | `src/layo/` | the layouts (`z2ui5_cl_gui_layo_*`), the authorization hook `z2ui5_if_gui_layo_auth`, the layout tables `z2ui5_t_uk1` / `z2ui5_t_uk2` and the cell-control structures `z2ui5_uik_s_*` |
| `var` | `src/var/` | the select-options (`z2ui5_cl_gui_var_filter`), the selection variants (`z2ui5_cl_gui_var_pop_read`, `_save`, `_db`) and their table `z2ui5_t_uk3` |
| `util` | `src/util/` | the vendored abap-util copies `z2ui5_cl_gui_util_context`, `_xlsx`, `_db` (table `z2ui5_t_uk4`), `z2ui5_cx_gui_util_error`, and the mirrors ajson (`src/util/ajs`, `z2ui5_*_gui_ajs*`) and S-RTTI (`src/util/srt`, `z2ui5_c*_gui_srt*`) - see "Utility Access" |
| - | `src/rep/` | the report, taken over from abap-cloud-gui (2026-11): `z2ui5_cl_gui_report` (the base class of a report: selection screen, event blocks, `WRITE` list, messages), `_selscreen`, `_list`, `_command`, `_memory`, `_frontend` (`cl_gui_frontend_services`), `_demo_output`, `_pdf`, `_log`, its own popups (`_popup`, `_dialog`, `_msg`, `_range`, `_select`, `_file`, `_transport`), the selection variants (`_variant`, `_variant_db`, table `z2ui5_t_19`, data elements `z2ui5_gui_var_*`) and `z2ui5_cl_gui_context` (its RTTI and conversion helpers) |
| - | `src/alv/` | the ALV of a report: `z2ui5_cl_gui_alv`, `_alv_grid`, `_alv_toolbar`, `_salv_*`, the ALV tree `_tree`, the layouts (`_layout`, `_layout_db`, table `z2ui5_t_18`) |
| - | `src/ctl/` | the SAP GUI controls: `z2ui5_cl_gui_gui` (the stand-in of `cl_gui_control`), `_container`, `_easy_split`, `_textedit`, `_html_viewer`, `_picture`, `_browser`, `_chart`, `_toolbar`, `_simple_tree`, `_column_tree`, `_list_tree`, and `_view`, their view |
| - | `src/` | `z2ui5_cl_gui_app_migrate`, the one app of the kit: it copies the saved layouts and variants of the old addons |
| samples | `src/samples/` | `z2ui5_cl_gui_<area>_smp_<nn>` |

The packages `rep`, `alv` and `ctl` carry no area in their object names -
they mirror the classic ones (`cl_gui_alv_grid` is `z2ui5_cl_gui_alv_grid`)
and would not fit 25 characters with one. report2UI5 (the converter, a Node
tool of its own) writes report classes against these names. Their samples are
`z2ui5_cl_gui_sample_nn` in `src/samples/`.

- **An app has `_app_` in its name, a popup `_pop_`** - in its area:
  `z2ui5_cl_gui_layo_pop_sel`, `z2ui5_cl_gui_var_pop_read`; the popups of
  the `pop` area carry it as their area.
- **25 characters at most** (the namespace rename adds up to five): with
  `z2ui5_cl_gui_pop_` 8 are left for the name - that is why the popups have
  short names (`confirm`, `val_help`, `dtelsrch`). A transparent table has 11
  (`z2ui5_t_uk1`).
- **The tables and structures keep their names** once released - saved
  layouts and variants live in them.
- **Cell controls of the layouts** are found by the end of the structure
  name (`*_UIK_S_ICON`, ...) in `z2ui5_cl_gui_layo_builder` - a pattern, so a
  renamed installation and an app's own structures match too.
- The old names, for the README's table and for `z2ui5_cl_gui_app_migrate`:
  layout-management `z2ui5_cl_layo_*` / `z2ui5_t_11`, `_12`; popups
  `z2ui5_cl_popup_*`; range-filter `z2ui5_cl_sel_*` / `z2ui5_t_13`.

## main is 7.02 code, `cloud` is built from it

`main` is written in the syntax of NetWeaver 7.02 - generated with abaplint
(2026-11-29: the former `main` downported once, `npm run downport`) - so one
branch serves every release from 7.02 on. `abaplint.jsonc` lints it as v702:
code in newer syntax fails there; `npm run downport` turns it into 7.02
(`abaplint --fix abaplint.jsonc`). Write 7.02 or downport before committing.

ABAP Cloud takes ABAP SQL in strict mode only. `.github/scripts/build-cloud.mjs`
writes the branch `cloud` from `main`: the `@` of the host variables (the
quick fix of `sql_escape_host_variables`, `.github/abaplint/cloud_fix.jsonc`)
and `UP TO n ROWS` behind `INTO` - nothing else differs - and lints the result
with `.github/abaplint/abap_cloud.jsonc`. A SELECT form the script does not
know fails `npm run check:cloud`: teach the script, do not edit `cloud`.

The abap2UI5-linter rules `boolc-instead-of-xsdbool` and `lifecycle-is-initial`
are off (`abap2ui5lint.jsonc`): 7.02 has no `xsdbool( )` and no predicative
method call, so `boolc( )` and `IF client->check_on_init( ) IS NOT INITIAL` are
what the downport writes.

The abap-util copies and the mirrors are downported as well. `sync-check`
compares them with the master, which is not 7.02: a refresh takes the master's
methods and runs `npm run downport` over them (`vendor-mirror.yaml` does so for
the mirrors); the downported methods then differ from the master in form only.

## Utility Access

`src/util` holds **renamed copies** from the
[abap-util](https://github.com/abap-util/abap-util) master catalog. abapGit
has no dependency management, so utilities are vendored, not referenced -
and ui-kit vendors them **for the addons built on it as well**:
app-table-cockpit and sql-console call `z2ui5_cl_gui_util_*` instead of
keeping copies of their own. So the copy holds what ui-kit **and its
consumers** use, nothing more:

| Object | Copy of | Used by |
|---|---|---|
| `z2ui5_cl_gui_util_context` | `zabaputil_cl_util_context`, trimmed to the methods reached plus their helpers | all |
| `z2ui5_cl_gui_util_xlsx` | `zabaputil_cl_util_xlsx`, as-is | app-table-cockpit, sql-console (export, import) |
| `z2ui5_cl_gui_util_db` / `z2ui5_t_uk4` | `zabaputil_cl_util_db` / `zabaputil_t_91`; `load_by_id` left out (it read any user's row) | sql-console (history) |
| `z2ui5_cx_gui_util_error` | `zabaputil_cx_util_error`, as-is | all |
| `src/util/ajs` | abap-util/mirror-ajson (`.github/vendor-mirror.json`) | `json_parse( )` / `json_stringify( )` |
| `src/util/srt` | abap-util/mirror-srtti (`.github/vendor-mirror.json`) | `xml_srtti_*( )` |

A method a consumer needs and the copy has not is taken from the master
with its helpers, here - not in the consumer. The filter methods
(`filter_get_sql_where( )`, `filter_itab( )`, ...) are public API that the
README documents. `.github/scripts/vendor-mirror.mjs` refreshes the mirrors
(monthly, `vendor-mirror.yaml`); abaplint reports nothing for them, and the
style rules skip the abap-util copies (`abaplint.jsonc`): they stay as
abap-util ships them.

1. **Never the legacy `z2ui5_cl_util*` / `z2ui5_cx_util_error`.** They left
   the core with its `src/99/01` for
   [abap2UI5-ext](https://github.com/abap2UI5/abap2UI5-ext); this addon used
   them until 2026-11 and needed abap2UI5-ext installed for it. Every utility
   call goes through `z2ui5_cl_gui_util_context`, and nothing of abap2UI5-ext is
   declared in the abaplint configs or cloned by `npm run unit`.
2. **New methods are added locally** to `z2ui5_cl_gui_util_context`; if abap-util
   already has the method, copy it from there with its private helpers. Keep
   what goes there generic - layout logic stays in the layout classes.
3. **Periodic AI sync-back** merges what was added or fixed here into
   abap-util. The differences to the master today are named in
   `.github/abap-util.json` (`settled`, `own`): the S-RTTI class allow-list
   of `xml_srtti_parse_pair( )` (`xml_srtti_check_classes( )`), the table
   name check `db_get_table_name( )`, and `EMPTY KEY` where abaplint's
   `avoid_use` refuses `DEFAULT KEY`.

`.github/abap-util.json` names the copies and their masters for abap-util's
`sync-check`: with abap-util checked out next to this repository,
`node ../abap-util/.github/scripts/sync-check.mjs --consumer . --report`
lists every method whose body or declaration differs from the master and
every method only this copy has. `commit` is the abap-util commit the copies
match: run the script without `--report` at that commit and it fails on any
difference that is not named under `settled` or `own`. After a refresh, set
`commit` to the commit the copies were taken from.

## Dependencies

Installed alongside via abapGit; declared in the abaplint configs:

* [abap2UI5](https://github.com/abap2UI5/abap2UI5) — nothing else; the
  utilities are vendored, see "Utility Access". **Pinned to a release tag**
  (the `"branch"` key of the core dependency, abap2UI5 CONVENTIONS §9): users
  install a release next to this addon, so the checks run against that
  release and not against the framework's `main`. The abaplint configs
  (the downported `<tag>-702` form in `abaplint.jsonc`,
  `.github/abaplint/abap_cloud.jsonc`; the namespace rename
  clones the core at the pin of `abaplint.jsonc`) and the unit runner
  (`.github/scripts/unit.mjs`) carry the pin; read and move it only with
  `scripts/core-pin.mjs` (`get` fails when they disagree). `bump-deps.yaml`
  moves it monthly to the newest release, in its one pull request whose
  checks run against it (`bump-core.yaml` does it alone, by hand), and the
  scheduled run of `ci` checks once against the core's `main` as the canary
  (`core-pin.mjs set main`, never committed). Do not drop the key: abaplint
  then clones `main` silently.

## Coding Style

Follows the abap2UI5 core conventions (see its
[AGENTS.md](https://github.com/abap2UI5/abap2UI5/blob/main/AGENTS.md)): Clean
ABAP with Hungarian prefixes, backtick string literals, 7.02 syntax on `main` (`boolc( )` where newer code writes `xsdbool( )`). After a
functional method call, do not read `sy-subrc` (it is undefined) — check the
returned value instead.

## Validation

Run `npm run check` before considering changes complete: it runs the same
abaplint, abap2UI5-linter and rename steps as CI, and all of them must pass.
CI comes from the shared CI template of abap2UI5-addons (reusable workflows in
[rap-ext](https://github.com/abap2UI5-addons/rap-ext/blob/main/.github/ci/README.md),
pinned by commit in the `uses:` lines and moved by `bump-deps`):

* `ci` - one job per check: abaplint against 7.02 (`abaplint.jsonc`),
  `abap2ui5lint` (the app classes and their views, `abap2ui5lint.jsonc`),
  `unit` - the ABAP Unit tests on abap2UI5's transpiled Node runtime, the
  way abap2UI5 tests itself: `npm run unit` (`.github/scripts/unit.mjs`)
  copies the packages into a checkout of abap2UI5 at the release pin (`main`
  in the weekly canary), downports, transpiles and runs the tests of this
  repository's classes - `rename`, the namespace-rename check (`npm run
  rename`, `.github/scripts/rename.mjs`), and `npm run check:cloud`, the
  ABAP Cloud gate of a pull request: `.github/scripts/build-cloud.mjs --check`
  builds the branch `cloud` from a scratch copy of `src/` in `build/cloud`
  and lints it with `.github/abaplint/abap_cloud.jsonc`
* `ci-cloud` — writes the branch `cloud` on every push to `main` (`npm run
  auto_cloud`) and force-pushes it: one commit on top of the `main` commit
  it was built from, with a `Source-Commit` trailer. Never commit to `cloud`
  by hand
* `build-rename`, `deploy-pages`, `bump-deps` — calls of the template
* `bump-core` — moves the abap2UI5 release pin, see Dependencies

Several addons pin this repository by commit in their `.github/deps.json`;
their monthly `bump-deps` moves the pin, and their weekly `ci` run checks
this repository's `main` tip.

All `.abap`/`.xml`/config files are LF-only (`.gitattributes` enforces it).

## Namespace rename

`npm run rename` (CI: the `rename` job of `ci`) and the manual `build-rename` workflow
are abap2UI5's namespace rename for this addon - `.github/scripts/rename.mjs`,
the same file in every addon that has one. Every `z2ui5_` object becomes
`<name>_...`, for a customer name such as `ZMYUI5` or a registered namespace
such as `/CA2UI5/` (at most 10 characters), and so does every reference to
abap2UI5 and to the addons this one builds on: the branch `rename_<name>` runs
on an abap2UI5 renamed with the same name by its own `build-rename`. What
follows from it:

- Every object name has at most 25 characters (a transparent table
  11, an ICF node 10) - 30 minus what the longest new name adds.
- No literal names a `z2ui5_` object: the rename rewrites references, never a
  literal. Derive the name - from a typed reference, or behind the prefix of
  the class's own name.
- A change that spans several repositories: `RENAME_DEPS_FROM=<dir> npm run
  rename` takes the dependencies from the clones in `<dir>`.
