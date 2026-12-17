# Changelog

## robview 0.1.1

### Security

- PDF reports no longer run R code or LaTeX commands contained in the
  `title`, `author` or `date` of
  [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md).
  These are now printed exactly as typed. This matters most where the
  Shiny app is open to other people. To use a computed date, pass its
  value, e.g. `date = format(Sys.Date())`.

### Bug fixes

- Custom colours (a vector of hex codes) are now matched to the
  judgement levels in the tool’s own order, e.g. Low, Some concerns,
  High. They used to follow the order in which levels first appeared in
  the data, so “High” could be drawn in the colour meant for “Low”. **If
  you reordered your colours to work around this, put them back in the
  tool’s order.**
- Numeric `Effect`, `CI_lower` and `CI_upper` columns are no longer
  treated as risk-of-bias domains.
  [`rob_traffic_light()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_traffic_light.md)
  and
  [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md)
  stopped with an error on such data, and
  [`rob_summary()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary.md)
  drew the numbers as judgements.
- [`rob_forest_interactive()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_forest_interactive.md)
  now respects `null_value`, `log_scale`, `effect_label`, `colour` and
  the other
  [`rob_forest()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_forest.md)
  options. It always drew the null line at 0 on a linear axis.
- Repeated study labels are numbered, with a warning, so that each row
  is drawn. Rows used to be drawn on top of each other in
  [`rob_traffic_light()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_traffic_light.md)
  and to stop
  [`rob_forest()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_forest.md)
  with an error.
- [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md):
  figures in Word reports keep their proportions, and the data table
  fits the page instead of being cut off.

### Improvements

- [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md)
  explains how to install LaTeX or Pandoc when a PDF report needs them
  and they are missing.
- The vignette now also runs its interactive-plot, Word-report and
  data-import examples, and its figures are sharper and have alternative
  text.
- The README shows an example of each plot type.
- Shiny app: changing the tool keeps data you uploaded or edited, the
  Generic template has domain columns, and only report formats that can
  be created are offered.

## robview 0.1.0

CRAN release: 2026-12-07

### New package

robview is a ground-up redesign of the `robvis` package (McGuinness &
Higgins, 2021;
[doi:10.1002/jrsm.1411](https://doi.org/10.1002/jrsm.1411)), fixing a
number of its reported issues and adding extensive new functionality.

### Interactive Shiny app

- [`rob_app()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_app.md)
  — launches a full-featured browser-based GUI
  - Upload CSV or Excel (.xlsx/.xls) data files
  - Inline cell editing with colour-coded judgement cells
  - All 4 plot types with live preview
  - Download figures (PNG/SVG/PDF, custom DPI and dimensions)
  - Generate formatted Word or PDF reports
  - Export data as CSV or Excel

### New assessment tools

- **ROBIS** — Risk Of Bias In Systematic reviews (Whiting et al., 2016)
- **PROBAST** — Prediction model Risk Of Bias ASsessment Tool (Wolff et
  al., 2019)
- **NOS-Cohort** — Newcastle-Ottawa Scale for cohort studies
- **NOS-CaseControl** — Newcastle-Ottawa Scale for case-control studies
- **NOS-CrossSectional** — Newcastle-Ottawa Scale adapted for
  cross-sectional studies
- **QUADAS-C** — QUADAS-2 extension for comparative diagnostic accuracy
  studies
- **GRADE** — Grading of Recommendations, Assessment, Development and
  Evaluation
- **ROB2-Cluster** — RoB 2 for cluster-randomised trials

### New plot types

- [`rob_nos_star()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_nos_star.md)
  — three-panel Newcastle-Ottawa star plot
- [`rob_forest()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_forest.md)
  — paired forest plot + ROB traffic-light symbols
- [`rob_summary_interactive()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary_interactive.md)
  — plotly wrapper for summary bar chart
- [`rob_traffic_light_interactive()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_traffic_light_interactive.md)
  — plotly wrapper for traffic-light plot
- [`rob_forest_interactive()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_forest_interactive.md)
  — plotly wrapper for forest plot

### New export functions

- [`rob_save()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_save.md)
  — save any plot to PNG, JPEG, SVG, PDF, TIFF, EPS
- [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md)
  — one-call Word (.docx) or PDF report with summary + traffic-light +
  data table

### Bug fixes (inherited from robvis)

- **\#131** — Summary chart no longer truncates inputs with \>8 domains.
  Dynamic column slicing replaces the hard-coded limit.
- **\#131** — Colour aesthetic mismatch error when custom palettes used
  in traffic-light plot fixed by adding
  `scale_colour_manual(guide = "none")`.
- **\#151** — “Serious” judgement level now renders correctly in all
  plot types.
- **\#164** — Single-study inputs no longer crash
  [`rob_traffic_light()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_traffic_light.md).
- **\#156** — ROBINS-I uses the Version 2 (November 2024) domain order
  (D2 = Classification of interventions; D3 = Selection of
  participants), and no longer lists “High”, which is not a ROBINS-I
  judgement level.
- **ROBINS-E** — domains and judgement scale now follow Higgins et al.
  (2024): D2 = Measurement of the exposure, D4 = Post-exposure
  interventions, judgements Low / Some concerns / High / Very high (a
  new “Very high” colour is included in both palettes). The citation now
  points to
  [doi:10.1016/j.envint.2024.108602](https://doi.org/10.1016/j.envint.2024.108602).
- **\#148** — Domain caption no longer overlaps the judgement legend.
- **\#81** — Study labels are always horizontal in traffic-light plots.
- **QUADAS-2** — Full support for the three applicability domains
  (A1–A3).

### Other improvements

- Judgement labels are standardised automatically (case-insensitive;
  `"NI"`, `"no info"`, `"some concern"` etc. all accepted).
- [`rob_tools()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_tools.md)
  lists all supported tools with full citations.
- [`rob_example_data()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_example_data.md)
  loads any bundled CSV dataset by name.
- `colour = "colourblind"` palette added to all plot functions.
- `label = TRUE` in
  [`rob_traffic_light()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_traffic_light.md)
  prints abbreviated judgement codes inside each symbol with automatic
  black/white contrast.
- Sharper figures: the Shiny app’s plot preview now renders at 120 dpi
  (was the Shiny default of 72 dpi, which looked blurry), and images
  embedded in
  [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md)
  Word/PDF output are generated at 300 dpi (was 200 dpi) to match
  [`rob_save()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_save.md)’s
  publication-quality default.
- [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md)
  no longer has a default `output_file`; supply a path explicitly.
- `rob_nos_star(add_ci = TRUE)` now requires user-supplied `CI_lower` /
  `CI_upper` columns and no longer generates random intervals; the
  `seed` argument has been removed.
- Horizontal error bars use `geom_errorbar(orientation = "y")` instead
  of the deprecated `geom_errorbarh()` (ggplot2 \>= 4.0).
- GRADE now follows the tool’s two scales: domains are rated Not serious
  / Serious / Very serious and overall certainty High / Moderate / Low /
  Very low. “High” certainty is drawn in the favourable colour
  (previously the risk-of-bias colours were applied, which reversed
  their meaning). The example dataset was rebuilt to match.
- “Moderate” and “Serious” no longer share a colour, so ROBINS-I levels
  are distinguishable.
- The `"colourblind"` palette is now based on the Okabe-Ito colours
  (blue to vermillion) instead of a red-green scheme.
- [`rob_report()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md)
  adds the star plot for Newcastle-Ottawa tools and passes Windows paths
  and quoted titles safely to the PDF renderer.
- [`rob_save()`](https://abuawwadmhmd-art.github.io/robview/reference/rob_save.md)
  gives a clear error when ‘svglite’ is needed for SVG output.
- Shiny app: numeric columns stay numeric when cells are edited or rows
  are added; a forest-plot example can be loaded; the forest plot
  honours the axis label, log-scale and Overall options; reports honour
  the chosen palette; fonts fall back to system fonts when offline.
- **QUADAS-C** now has the four QUADAS-2 domains, as in the published
  tool (the non-existent “Comparative design” domain was removed), and
  cites Yang et al. (2021),
  [doi:10.7326/M21-2234](https://doi.org/10.7326/M21-2234).
- Corrected the QUIPS reference to Hayden et al. (2013),
  [doi:10.7326/0003-4819-158-4-201302190-00009](https://doi.org/10.7326/0003-4819-158-4-201302190-00009),
  and the GRADE DOI to
  [doi:10.1136/bmj.39489.470347.AD](https://doi.org/10.1136/bmj.39489.470347.AD).
