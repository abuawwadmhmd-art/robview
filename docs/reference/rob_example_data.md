# Load a robview example dataset from the bundled CSV files

Convenience function that reads one of the CSV files shipped in
`inst/extdata` and returns it as a data frame. Useful when you want to
inspect or export the raw example data.

## Usage

``` r
rob_example_data(name = NULL)
```

## Arguments

- name:

  Character. Dataset name, e.g. `"data_rob2"`. Run the function with no
  argument to see available names.

## Value

A data frame, or (invisibly) a character vector of available names when
called with no argument.

## Examples

``` r
rob_example_data()           # list available datasets
#> 
#> ── Available example datasets in robview ──
#> 
#> • data_grade
#> • data_nos_cc
#> • data_nos_cohort
#> • data_nos_cs
#> • data_probast
#> • data_quadas2
#> • data_quadas_c
#> • data_quips
#> • data_rob2
#> • data_rob2_forest
#> • data_robins_e
#> • data_robins_i
#> • data_robis
rob_example_data("data_rob2")
#>     Study            D1            D2            D3            D4            D5
#> 1 Study 1           Low           Low           Low           Low           Low
#> 2 Study 2           Low Some concerns           Low           Low           Low
#> 3 Study 3 Some concerns           Low           Low Some concerns           Low
#> 4 Study 4           Low           Low Some concerns           Low Some concerns
#> 5 Study 5          High          High          High           Low          High
#> 6 Study 6           Low Some concerns           Low           Low           Low
#> 7 Study 7 Some concerns           Low           Low           Low           Low
#> 8 Study 8           Low           Low           Low Some concerns           Low
#> 9 Study 9           Low Some concerns           Low           Low Some concerns
#>         Overall Weight
#> 1           Low   14.3
#> 2 Some concerns   12.1
#> 3 Some concerns    9.8
#> 4 Some concerns   11.5
#> 5          High    7.2
#> 6 Some concerns   13.6
#> 7 Some concerns   10.4
#> 8           Low   12.9
#> 9 Some concerns    8.2
```
