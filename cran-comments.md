## Resubmission

This is a resubmission. In response to the review of 16 March 2026
(Konstanze Lauseker) I have:

* Explained all acronyms in the Description field (RoB 2, ROBINS-I,
  ROBINS-E, QUADAS-2, QUADAS-C, QUIPS, ROBIS, PROBAST, NOS, GRADE) and put
  software names in single quotes.
* Removed every `\dontrun{}`:
  - `rob_save()` and the three `*_interactive()` examples now run
    unwrapped (each takes well under 5 s; the plotly examples are guarded
    by `requireNamespace("plotly")`).
  - `rob_report()` is wrapped in `\donttest{}` (it renders a Word
    document via 'officer'/'flextable').
  - `rob_app()` (Shiny) is wrapped in `if (interactive()) {}`.
* Removed the default output path of `rob_report()`; `output_file` must
  now be supplied by the user. `rob_save()` never had a default path.
* Examples, the vignette and the tests now write only to `tempdir()`
  (via `tempfile()`).

Additional changes since the first submission:

* Removed the unused 'ggtext' dependency from Imports.
* `rob_nos_star()` no longer calls `set.seed()` or generates random values;
  `add_ci = TRUE` now uses only user-supplied interval columns.
* Replaced `ggplot2::geom_errorbarh()`, which is deprecated in ggplot2 4.0.
* Tests no longer assign objects into the global environment.
* The vignette now evaluates its plotting code; only the interactive,
  report-export, file-import and Shiny chunks are shown without evaluation.
* Corrected the ROBINS-I, ROBINS-E and QUADAS-C domain definitions, the
  judgement scales and colour mapping for GRADE, and the references for
  QUADAS-C, QUIPS and GRADE.

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.
* The words flagged as possibly misspelled in DESCRIPTION are spelled
  correctly. They are names of assessment tools and their acronyms
  (RoB, QUADAS, ROBIS, PROBAST, "ASsessment" as capitalised in the PROBAST
  name) and proper names (Cochrane, McGuinness).

## Test environments

* local Windows 11, R 4.5.0
* GitHub Actions: ubuntu-latest (R devel, release, oldrel-1),
  macOS-latest (R release), windows-latest (R release)
* win-builder (R-devel, 2026-11-13 r90888)

## Downstream dependencies

* None. This is a new package.
