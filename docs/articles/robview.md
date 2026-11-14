# Getting started with robview

## Overview

**robview** produces publication-quality risk-of-bias visualizations for
a comprehensive range of evidence-synthesis assessment tools. It is a
ground-up redesign of the original
[robvis](https://github.com/mcguinlu/robvis) package (McGuinness &
Higgins, 2021; <doi:10.1002/jrsm.1411>), fixing a number of its reported
issues and adding support for seven new tools, interactive plots, NOS
star plots, paired forest + ROB plots, and Word/PDF report export.

### Supported tools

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

------------------------------------------------------------------------

## 1 Data format

Every **robview** function expects a data frame with:

| Column position | Content |
|----|----|
| **1** | Study (or outcome) identifier – character |
| **2 … n** | Domain judgements – character labels *or* integer star counts for NOS tools |
| **Last** (optional) | `Weight` – numeric, for weighted summary charts |

Judgement labels are **case-insensitive** and common abbreviations
(`NI`, `ni`, `no info`) are accepted automatically.

### Example: RoB 2

``` r

data_rob2 <- rob_example_data("data_rob2")
head(data_rob2)
#>     Study            D1            D2            D3            D4            D5
#> 1 Study 1           Low           Low           Low           Low           Low
#> 2 Study 2           Low Some concerns           Low           Low           Low
#> 3 Study 3 Some concerns           Low           Low Some concerns           Low
#> 4 Study 4           Low           Low Some concerns           Low Some concerns
#> 5 Study 5          High          High          High           Low          High
#> 6 Study 6           Low Some concerns           Low           Low           Low
#>         Overall Weight
#> 1           Low   14.3
#> 2 Some concerns   12.1
#> 3 Some concerns    9.8
#> 4 Some concerns   11.5
#> 5          High    7.2
#> 6 Some concerns   13.6
```

------------------------------------------------------------------------

## 2 Summary bar chart

``` r

rob_summary(data_rob2, tool = "ROB2")
#> ✔ rob_summary: ROB2 · 9 studies · 5 domains.
```

![](robview_files/figure-html/summary-basic-1.png)

Include the Overall judgement and use the colour-blind safe palette:

``` r

rob_summary(
  data_rob2,
  tool    = "ROB2",
  overall = TRUE,
  colour  = "colourblind"
)
#> ✔ rob_summary: ROB2 · 9 studies · 6 domains.
```

![](robview_files/figure-html/summary-options-1.png)

Supply your own hex colours (one per non-NI judgement level):

``` r

rob_summary(
  data_rob2,
  tool   = "ROB2",
  colour = c("#1A9850", "#FEE08B", "#D73027")  # Low / Some concerns / High
)
#> ✔ rob_summary: ROB2 · 9 studies · 5 domains.
```

![](robview_files/figure-html/summary-custom-colour-1.png)

------------------------------------------------------------------------

## 3 Traffic-light plot

``` r

rob_traffic_light(data_rob2, tool = "ROB2")
#> ✔ rob_traffic_light: ROB2 · 9 studies · 5 domains.
```

![](robview_files/figure-html/tfl-basic-1.png)

Show abbreviated labels inside each symbol:

``` r

rob_traffic_light(data_rob2, tool = "ROB2", label = TRUE, psize = 9)
#> ✔ rob_traffic_light: ROB2 · 9 studies · 5 domains.
```

![](robview_files/figure-html/tfl-labels-1.png)

------------------------------------------------------------------------

## 4 Working with ROBINS-I

robview uses the **ROBINS-I Version 2 (November 2024) domain order** (D2
= Classification of interventions; D3 = Selection of participants; these
were D3 and D2 in the 2016 tool), addressing issue \#156 in the original
package. ROBINS-I has no “High” level: judgements run Low \< Moderate \<
Serious \< Critical.

``` r

data_robins_i <- rob_example_data("data_robins_i")
rob_traffic_light(data_robins_i, tool = "ROBINS-I")
#> ✔ rob_traffic_light: ROBINS-I · 7 studies · 7 domains.
```

![](robview_files/figure-html/robins-i-1.png)

------------------------------------------------------------------------

## 5 QUADAS-2 with applicability domains

QUADAS-2 data may include both risk-of-bias columns (D1-D4) and
applicability columns (A1-A3). Pass the full data frame; the
applicability columns are displayed alongside the bias columns.

``` r

data_quadas2 <- rob_example_data("data_quadas2")
rob_traffic_light(data_quadas2, tool = "QUADAS-2", overall = TRUE)
#> ✔ rob_traffic_light: QUADAS-2 · 6 studies · 8 domains.
```

![](robview_files/figure-html/quadas2-1.png)

------------------------------------------------------------------------

## 6 Newcastle-Ottawa Scale – star plot

NOS data must contain **integer star counts** per domain (not
Low/Fair/Good labels).
[`rob_nos_star()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_nos_star.md)
handles the conversion and produces a three-panel figure.

``` r

data_nos_cohort <- rob_example_data("data_nos_cohort")
rob_nos_star(data_nos_cohort, tool = "NOS-Cohort")
#> ✔ rob_nos_star: NOS-Cohort · 9 studies · mean score 79%.
```

![](robview_files/figure-html/nos-star-1.png)

If you have intervals for the normalised score (0-1 scale, i.e. total
stars divided by 9), add them as `CI_lower` / `CI_upper` columns and set
`add_ci = TRUE`. robview never invents intervals; the values below are
placeholders for illustration only.

``` r

nos_ci <- data_nos_cohort
score  <- (nos_ci$Selection + nos_ci$Comparability + nos_ci$Outcome) / 9
nos_ci$CI_lower <- pmax(score - 0.1, 0)
nos_ci$CI_upper <- pmin(score + 0.1, 1)
rob_nos_star(nos_ci, tool = "NOS-Cohort", add_ci = TRUE)
#> ✔ rob_nos_star: NOS-Cohort · 9 studies · mean score 79%.
```

![](robview_files/figure-html/nos-star-ci-1.png)

Case-control variant:

``` r

data_nos_cc <- rob_example_data("data_nos_cc")
rob_nos_star(data_nos_cc, tool = "NOS-CaseControl")
#> ✔ rob_nos_star: NOS-CaseControl · 9 studies · mean score 77.8%.
```

![](robview_files/figure-html/nos-cc-1.png)

------------------------------------------------------------------------

## 7 Paired forest + ROB plot

``` r

data_rob2_forest <- rob_example_data("data_rob2_forest")
rob_forest(data_rob2_forest, tool = "ROB2", null_value = 0)
#> ✔ rob_forest: ROB2 · 9 studies · 5 ROB domains.
```

![](robview_files/figure-html/forest-1.png)

For odds ratios / risk ratios, use `log_scale = TRUE` and
`null_value = 1`:

``` r

or_data <- data_rob2_forest
or_data[c("Effect", "CI_lower", "CI_upper")] <-
  exp(or_data[c("Effect", "CI_lower", "CI_upper")])
rob_forest(or_data, tool = "ROB2", null_value = 1, log_scale = TRUE,
           effect_label = "Odds ratio (95% CI)")
#> ✔ rob_forest: ROB2 · 9 studies · 5 ROB domains.
```

![](robview_files/figure-html/forest-or-1.png)

------------------------------------------------------------------------

## 8 New tools: ROBIS, PROBAST, GRADE

``` r

data_robis <- rob_example_data("data_robis")
rob_summary(data_robis, tool = "ROBIS", overall = TRUE)
#> ! No Weight column found; using equal weights.
#> ✔ rob_summary: ROBIS · 6 studies · 5 domains.
```

![](robview_files/figure-html/robis-1.png)

``` r

data_probast <- rob_example_data("data_probast")
rob_traffic_light(data_probast, tool = "PROBAST")
#> ✔ rob_traffic_light: PROBAST · 6 studies · 4 domains.
```

![](robview_files/figure-html/probast-1.png)

``` r

data_grade <- rob_example_data("data_grade")
rob_summary(data_grade, tool = "GRADE", overall = TRUE)
#> ✔ rob_summary: GRADE · 6 studies · 6 domains.
```

![](robview_files/figure-html/grade-1.png)

------------------------------------------------------------------------

## 9 Interactive plots

Interactive versions require the **plotly** package. They wrap the
static plots with hover tooltips and zoom.

``` r

# install.packages("plotly")
rob_summary_interactive(data_rob2, tool = "ROB2")
rob_traffic_light_interactive(data_rob2, tool = "ROB2")
```

------------------------------------------------------------------------

## 10 Saving figures and reports

### PNG / JPEG

``` r

p <- rob_summary(data_rob2, tool = "ROB2")
#> ✔ rob_summary: ROB2 · 9 studies · 5 domains.
# Write to a temporary location here; use your own path in practice.
out_png <- tempfile(fileext = ".png")
out_jpg <- tempfile(fileext = ".jpg")
rob_save(p, out_png, width = 9, height = 5, dpi = 300)
#> ✔ Saved:
#> C:\Users\abuaw\AppData\Local\Temp\RtmpMvACRC\file50b48d77d3f.png
rob_save(p, out_jpg, width = 9, height = 5, dpi = 300)
#> ✔ Saved:
#> C:\Users\abuaw\AppData\Local\Temp\RtmpMvACRC\file50b452d218a7.jpg
```

### Word report

Requires **officer** and **flextable**:

``` r

rob_report(
  data        = data_rob2,
  tool        = "ROB2",
  output_file = file.path(tempdir(), "rob_assessment.docx"),
  title       = "Risk-of-Bias Assessment",
  author      = "Reviewer Name",
  overall     = TRUE
)
```

### PDF report

Requires **rmarkdown** (and a LaTeX distribution):

``` r

rob_report(
  data        = data_rob2,
  tool        = "ROB2",
  output_file = file.path(tempdir(), "rob_assessment.pdf"),
  title       = "Risk-of-Bias Assessment"
)
```

------------------------------------------------------------------------

## 11 Importing data

``` r

# From Excel (requires readxl)
library(readxl)
my_data <- read_excel("rob_assessments.xlsx")
rob_summary(my_data, tool = "ROB2")

# From CSV
my_data <- read.csv("rob_assessments.csv", check.names = FALSE)
rob_summary(my_data, tool = "ROBINS-I")
```

Column names do not need to match the full domain names – robview uses
column **position** when names do not match the template.

------------------------------------------------------------------------

## 12 Generic template

For any tool not in the list, use `tool = "Generic"`. All non-Study,
non-Weight columns are treated as domains.

``` r

custom <- data.frame(
  Study        = paste0("Study ", 1:5),
  Eligibility  = c("Low", "Low", "High", "Unclear", "Low"),
  Blinding     = c("Low", "Some concerns", "Low", "Low", "High"),
  Attrition    = c("Low", "Low", "Some concerns", "Low", "Low"),
  Overall      = c("Low", "Low", "High", "Unclear", "Low"),
  stringsAsFactors = FALSE
)
rob_traffic_light(custom, tool = "Generic", overall = TRUE)
#> ✔ rob_traffic_light: Generic · 5 studies · 4 domains.
```

![](robview_files/figure-html/generic-1.png)

------------------------------------------------------------------------

## 13 Shiny app

Everything above is also available without writing code. The app lets
you upload a CSV or Excel file (or load an example), edit the table in
the browser, preview each plot type, and download figures or a Word/PDF
report.

``` r

# install.packages(c("shiny", "bslib", "DT", "shinycssloaders"))
rob_app()
```

------------------------------------------------------------------------

## Bug fixes vs robvis

| Issue | robvis | robview fix |
|----|----|----|
| \>8 domain truncation (#131) | Open | Dynamic column slicing |
| Colour aesthetic mismatch (#131) | Open | `scale_colour_manual(guide="none")` added |
| `"Serious"` not rendered (#151) | Open | Retained in all palettes |
| Single-study crash (#164) | Open | Factor levels handled for n=1 |
| ROBINS-I domain order (#156) | Open | Version 2 (Nov 2024) order: D2 Classification, D3 Selection |
| Study labels vertical (#81) | Closed | `axis.text.y` always `angle=0` |
| Caption overlaps legend (#148) | Open | `margin(t=8)` on caption |
| QUADAS-2 applicability missing | Open | Full A1-A3 support added |

------------------------------------------------------------------------

## References

McGuinness LA, Higgins JPT (2021). Risk-of-bias VISualization (robvis):
An R package and Shiny web app for visualizing risk-of-bias assessments.
*Research Synthesis Methods*, 12(1), 55-61. <doi:10.1002/jrsm.1411>
