# Newcastle-Ottawa Scale star plot

Produces a three-panel publication figure for NOS assessments:

1.  **Study panel** – study labels with percentage score.

2.  **Forest panel** – score bar, optionally with user-supplied interval
    bars (see `add_ci`).

3.  **Star grid panel** – filled \* stars (earned) and hollow \* stars
    (unearned) per domain, coloured by domain maximum.

## Usage

``` r
rob_nos_star(
  data,
  tool = "NOS-Cohort",
  show_empty = TRUE,
  add_ci = FALSE,
  star_colour = "goldenrod",
  empty_colour = "#d0d0d0",
  bar_colour = "steelblue",
  quiet = FALSE
)
```

## Arguments

- data:

  A data frame. The first column must be study identifiers. Domain
  columns must contain **integer star counts** (not Low/Fair/Good
  labels). For `NOS-Cohort`: columns named `Selection`, `Comparability`,
  `Outcome`; for `NOS-CaseControl`: `Selection`, `Comparability`,
  `Exposure`; for `NOS-CrossSectional`: `Sample`, `Comparability`,
  `Outcome`.

- tool:

  One of `"NOS-Cohort"`, `"NOS-CaseControl"`, `"NOS-CrossSectional"`.

- show_empty:

  Logical. Show hollow \* for unearned stars. Default `TRUE`.

- add_ci:

  Logical. Draw interval bars on the score panel. Default `FALSE`. If
  `TRUE`, `data` must contain numeric columns `CI_lower` and `CI_upper`
  giving the interval on the normalised 0-1 scale (total score divided
  by the maximum score). No intervals are invented when these columns
  are absent; an error is raised instead.

- star_colour:

  Colour of filled stars. Default `"goldenrod"`.

- empty_colour:

  Colour of empty stars. Default `"#d0d0d0"`.

- bar_colour:

  Colour of forest plot bars. Default `"steelblue"`.

- quiet:

  Logical. Suppress messages. Default `FALSE`.

## Value

A patchwork object combining the three panels.

## Examples

``` r
rob_nos_star(data_nos_cohort, tool = "NOS-Cohort")
#> ✔ rob_nos_star: NOS-Cohort · 9 studies · mean score 79%.

rob_nos_star(data_nos_cohort, tool = "NOS-Cohort", show_empty = FALSE)
#> ✔ rob_nos_star: NOS-Cohort · 9 studies · mean score 79%.
```
