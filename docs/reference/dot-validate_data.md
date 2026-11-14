# Validate and pre-process input data for robview functions

Validate and pre-process input data for robview functions

## Usage

``` r
.validate_data(data, tool, overall = FALSE, weighted = FALSE)
```

## Arguments

- data:

  A data frame.

- tool:

  Tool name string.

- overall:

  Logical; whether an Overall column is expected.

- weighted:

  Logical; whether a Weight column is expected.

## Value

Invisibly returns the validated, standardised data frame.
