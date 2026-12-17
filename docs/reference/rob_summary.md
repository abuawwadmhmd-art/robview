# Risk-of-bias summary bar chart

Produces a weighted (or unweighted) stacked horizontal bar chart
summarising the proportion of studies at each judgement level, for each
domain of the specified assessment tool.

## Usage

``` r
rob_summary(
  data,
  tool = "ROB2",
  overall = FALSE,
  weighted = TRUE,
  colour = "cochrane",
  quiet = FALSE
)
```

## Arguments

- data:

  A data frame. The first column must be the study identifier. Domain
  columns follow, and an optional `Weight` column may appear as the last
  column. For NOS tools the domain columns must contain *integer star
  counts*; for all other tools they must contain judgement labels (e.g.
  `"Low"`, `"High"`).

- tool:

  Character string identifying the assessment tool. Run
  [`rob_tools()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_tools.md)
  for valid options.

- overall:

  Logical. If `TRUE`, an "Overall" bar is included. Default `FALSE`.

- weighted:

  Logical. If `TRUE` (default) the bar lengths reflect study weights
  from a `Weight` column; if `FALSE` each study counts equally.

- colour:

  Colour palette: `"cochrane"` (default), `"colourblind"`, or a
  character vector of hex codes: one per judgement level present in the
  data, leaving out "No information", in the tool's own order (e.g. Low,
  Some concerns, High).

- quiet:

  Logical. Suppress informational messages. Default `FALSE`.

## Value

A `ggplot` object. Add further ggplot2 layers as needed.

## References

McGuinness & Higgins (2021)
[doi:10.1002/jrsm.1411](https://doi.org/10.1002/jrsm.1411)

## Examples

``` r
rob_summary(data_rob2, tool = "ROB2")
#> ✔ rob_summary: ROB2 · 9 studies · 5 domains.

rob_summary(data_rob2, tool = "ROB2", overall = TRUE, colour = "colourblind")
#> ✔ rob_summary: ROB2 · 9 studies · 6 domains.
```
