# Paired forest plot with risk-of-bias symbols

Produces a side-by-side figure combining a standard meta-analysis forest
plot (effect estimates with confidence intervals) and a traffic-light
risk-of-bias column. This directly addresses the long-standing feature
request in the original robvis package.

## Usage

``` r
rob_forest(
  data,
  tool = "ROB2",
  overall = FALSE,
  colour = "cochrane",
  effect_label = "Effect Estimate (95% CI)",
  null_value = 0,
  log_scale = FALSE,
  rob_cols = NULL,
  psize = 8,
  quiet = FALSE
)
```

## Arguments

- data:

  A data frame with the following columns:

  Study

  : Study identifier (character).

  Effect

  : Point estimate (numeric).

  CI_lower

  : Lower bound of the confidence interval (numeric).

  CI_upper

  : Upper bound of the confidence interval (numeric).

  Weight

  : Optional. Relative weight (numeric). Used to scale the forest plot
    diamond if provided.

  ...

  : One or more ROB domain columns (character judgement labels).

- tool:

  Character. Assessment tool name (see
  [`rob_tools`](https://abuawwadmhmd-art.github.io/robview/reference/rob_tools.md)).

- overall:

  Logical. Include Overall ROB column. Default `FALSE`.

- colour:

  Colour palette for ROB symbols (see
  [`rob_summary`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary.md)).
  Default `"cochrane"`.

- effect_label:

  Character. x-axis label for the effect panel. Default
  `"Effect Estimate (95% CI)"`.

- null_value:

  Numeric. Value of the null effect (vertical reference line). Default
  `0` (for MD/SMD). Use `1` for OR/RR.

- log_scale:

  Logical. Plot x-axis on log scale (for OR/RR/HR). Default `FALSE`.

- rob_cols:

  Integer. Number of ROB domain columns to show on the right. `NULL`
  (default) shows all.

- psize:

  Numeric. ROB symbol size. Default `8`.

- quiet:

  Logical. Suppress messages. Default `FALSE`.

## Value

A patchwork object.

## Examples

``` r
rob_forest(data_rob2_forest, tool = "ROB2", null_value = 0)
#> ✔ rob_forest: ROB2 · 9 studies · 5 ROB domains.
```
