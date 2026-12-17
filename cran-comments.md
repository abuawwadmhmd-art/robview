## Update

This is an update of robview 0.1.0, published on 7 December 2026. We are
submitting it soon after that release because it fixes a security problem and
incorrect results:

* Security: rob_report() ran R code contained in the title, author or date of
  a PDF report. This matters where the included Shiny app is open to other
  people. The values are now always treated as plain text.
* User-supplied colours could be assigned to the wrong judgement level,
  depending on the order of the rows.
* Other bug fixes are listed in NEWS.md.

It also responds to the comment that some vignettes do not execute any code:

* The interactive-plot, Word-report, CSV-import and Excel-import examples in
  the vignette are now executed whenever the suggested packages they use are
  installed, in addition to the plotting examples.
* Three short chunks are shown without being run: installing TinyTeX, the PDF
  report (needs LaTeX) and starting the Shiny app (runs until it is closed).

## R CMD check results

0 errors | 0 warnings | 0 notes

The check also passes with _R_CHECK_DEPENDS_ONLY_=true.

## Test environments

* local Windows 11, R 4.6.0
* win-builder, R-devel (2026-12-16 r91107)
* GitHub Actions: ubuntu-latest (R devel, release, oldrel-1),
  macOS-latest (R release), windows-latest (R release)

## Downstream dependencies

None on CRAN.
