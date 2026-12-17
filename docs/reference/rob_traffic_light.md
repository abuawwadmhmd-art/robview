# Risk-of-bias traffic-light plot

Produces a matrix ("traffic-light") plot displaying every domain-level
judgement for every study as a coloured symbol.

## Usage

``` r
rob_traffic_light(
  data,
  tool = "ROB2",
  overall = FALSE,
  colour = "cochrane",
  psize = 10,
  label = FALSE,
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

- colour:

  Colour palette: `"cochrane"` (default), `"colourblind"`, or a
  character vector of hex codes: one per judgement level present in the
  data, leaving out "No information", in the tool's own order (e.g. Low,
  Some concerns, High).

- psize:

  Numeric. Point (symbol) size. Default `10`.

- label:

  Logical. If `TRUE`, abbreviated judgement labels are printed inside
  each symbol. Default `FALSE`.

- quiet:

  Logical. Suppress informational messages. Default `FALSE`.

## Value

A `ggplot` object.

## Examples

``` r
rob_traffic_light(data_rob2, tool = "ROB2")
#> ✔ rob_traffic_light: ROB2 · 9 studies · 5 domains.

rob_traffic_light(data_robins_i, tool = "ROBINS-I", psize = 8)
#> ✔ rob_traffic_light: ROBINS-I · 7 studies · 7 domains.
```
