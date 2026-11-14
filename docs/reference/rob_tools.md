# List all supported risk-of-bias assessment tools

Returns a character vector of tool names recognised by robview. Pass any
of these strings as the `tool` argument to
[`rob_summary`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary.md),
[`rob_traffic_light`](https://abuawwadmhmd-art.github.io/robview/reference/rob_traffic_light.md),
[`rob_forest`](https://abuawwadmhmd-art.github.io/robview/reference/rob_forest.md),
or
[`rob_nos_star`](https://abuawwadmhmd-art.github.io/robview/reference/rob_nos_star.md).

## Usage

``` r
rob_tools()
```

## Value

A named character vector of tool identifiers (invisibly), with a
formatted message printed to the console.

## Examples

``` r
rob_tools()
#> 
#> ── Supported tools in robview ──
#> 
#> • ROB2: RoB 2: Revised tool for assessing risk of bias in randomised trials
#> • ROB2-Cluster: RoB 2 for cluster-randomised trials
#> • ROBINS-I: ROBINS-I: Risk Of Bias In Non-randomised Studies of Interventions
#> • ROBINS-E: ROBINS-E: Risk Of Bias In Non-randomized Studies - of Exposures
#> • QUADAS-2: QUADAS-2: Quality Assessment of Diagnostic Accuracy Studies
#> • QUADAS-C: QUADAS-C: Quality Assessment of Diagnostic Accuracy Studies -
#> Comparative
#> • QUIPS: QUIPS: Quality In Prognosis Studies
#> • ROBIS: ROBIS: Risk Of Bias In Systematic reviews
#> • PROBAST: PROBAST: Prediction model Risk Of Bias ASsessment Tool
#> • NOS-Cohort: Newcastle-Ottawa Scale for cohort studies
#> • NOS-CaseControl: Newcastle-Ottawa Scale for case-control studies
#> • NOS-CrossSectional: Newcastle-Ottawa Scale adapted for cross-sectional
#> studies
#> • GRADE: GRADE: Grading of Recommendations, Assessment, Development and
#> Evaluation
#> • Generic: Generic template (user-defined domains)
```
