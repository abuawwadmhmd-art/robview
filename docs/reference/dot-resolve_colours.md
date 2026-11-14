# Resolve colour palette to a named vector

Resolve colour palette to a named vector

## Usage

``` r
.resolve_colours(colour, judgements, tool = NULL)
```

## Arguments

- colour:

  "cochrane", "colourblind", or user hex vector

- judgements:

  character vector of unique judgement levels in data

- tool:

  optional tool name; `"GRADE"` uses certainty colours (High = best)
  instead of risk-of-bias colours (High = worst)

## Value

named character vector of colours
