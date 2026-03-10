## R CMD check results

0 errors | 0 warnings | 0 notes

* This is a new submission.
* All examples using external dependencies (shiny, plotly, officer, rmarkdown) 
  are wrapped in \dontrun{}.
* The package vignette uses pre-computed results to avoid long build times.
* Unicode characters in messages and labels use \\uXXXX escapes, 
  never literal non-ASCII characters in code.
* `stats`, `tools`, and `utils` are base R packages listed in Imports 
  because they are called explicitly via `::`.

## Test environments

* local R 4.x, Ubuntu 24
* GitHub Actions: ubuntu-latest (R release, devel, oldrel-1), 
                  macOS-latest (R release), windows-latest (R release)

## Downstream dependencies

* None — this is a new package.
