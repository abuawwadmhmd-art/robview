## Update

This is an update of robview 0.1.0, published on 7 December 2026. It fixes
incorrect results and responds to the comments received with that release.

* Vignette: more of the code is now executed. The interactive-plot,
  Word-report, CSV-import and Excel-import examples run whenever the suggested
  packages they use are installed. Only three short chunks are shown without
  being run: installing TinyTeX, the PDF report (needs LaTeX) and starting the
  Shiny app (runs until it is closed).
* README: added example figures for each plot type.
* Bug fixes, most importantly user-supplied colours being assigned to the
  wrong judgement level depending on the order of the rows. See NEWS.md.

## R CMD check results

0 errors | 0 warnings | 0 notes (local, Windows 11, R 4.6.0, --as-cran)

Also 0 errors | 0 warnings | 0 notes with _R_CHECK_DEPENDS_ONLY_=true.

## Test environments

* local Windows 11, R 4.6.0
* TO ADD before submission: GitHub Actions and win-builder (R-devel)

## Downstream dependencies

None on CRAN.
