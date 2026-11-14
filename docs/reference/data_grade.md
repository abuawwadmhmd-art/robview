# Example GRADE dataset

Certainty-of-evidence assessments for 6 hypothetical outcomes using
GRADE. The five domain columns rate the seriousness of the concern
(`"Not serious"`, `"Serious"`, `"Very serious"`); the `Overall` column
gives the resulting certainty (`"High"`, `"Moderate"`, `"Low"`,
`"Very low"`).

## Usage

``` r
data(data_grade)
```

## Format

A data frame with 6 rows and 8 columns (Outcome + 5 domains + Overall +
Weight).
