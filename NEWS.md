# robview (development version)

## robview 0.1.0

### New package

robview is a ground-up redesign of the `robvis` package
(McGuinness & Higgins, 2021; doi:10.1002/jrsm.1411), fixing all known
bugs and adding extensive new functionality.

### Interactive Shiny app

* `rob_app()` — launches a full-featured browser-based GUI
  * Upload CSV or Excel (.xlsx/.xls) data files
  * Inline cell editing with colour-coded judgement cells
  * All 4 plot types with live preview
  * Download figures (PNG/SVG/PDF, custom DPI and dimensions)
  * Generate formatted Word or PDF reports
  * Export data as CSV or Excel

### New assessment tools

* **ROBIS** — Risk Of Bias In Systematic reviews (Whiting et al., 2016)
* **PROBAST** — Prediction model Risk Of Bias ASsessment Tool (Wolff et al., 2019)
* **NOS-Cohort** — Newcastle-Ottawa Scale for cohort studies
* **NOS-CaseControl** — Newcastle-Ottawa Scale for case-control studies
* **NOS-CrossSectional** — Newcastle-Ottawa Scale adapted for cross-sectional studies
* **QUADAS-C** — QUADAS-2 extension for comparative diagnostic accuracy studies
* **GRADE** — Grading of Recommendations, Assessment, Development and Evaluation
* **ROB2-Cluster** — RoB 2 for cluster-randomised trials

### New plot types

* `rob_nos_star()` — three-panel Newcastle-Ottawa star plot
* `rob_forest()` — paired forest plot + ROB traffic-light symbols
* `rob_summary_interactive()` — plotly wrapper for summary bar chart
* `rob_traffic_light_interactive()` — plotly wrapper for traffic-light plot
* `rob_forest_interactive()` — plotly wrapper for forest plot

### New export functions

* `rob_save()` — save any plot to PNG, JPEG, SVG, PDF, TIFF, EPS
* `rob_report()` — one-call Word (.docx) or PDF report with summary +
  traffic-light + data table

### Bug fixes (inherited from robvis)

* **#131** — Summary chart no longer truncates inputs with >8 domains.
  Dynamic column slicing replaces the hard-coded limit.
* **#131** — Colour aesthetic mismatch error when custom palettes used
  in traffic-light plot fixed by adding `scale_colour_manual(guide = "none")`.
* **#151** — "Serious" judgement level now renders correctly in all plot types.
* **#164** — Single-study inputs no longer crash `rob_traffic_light()`.
* **#156** — ROBINS-I domain order corrected to the November 2024 revision
  (D2 = Selection of participants; D3 = Classification of interventions).
* **#148** — Domain caption no longer overlaps the judgement legend.
* **#81** — Study labels are always horizontal in traffic-light plots.
* **QUADAS-2** — Full support for the three applicability domains (A1–A3).

### Other improvements

* Judgement labels are standardised automatically (case-insensitive;
  `"NI"`, `"no info"`, `"some concern"` etc. all accepted).
* `rob_tools()` lists all supported tools with full citations.
* `rob_example_data()` loads any bundled CSV dataset by name.
* `colour = "colourblind"` palette added to all plot functions.
* `label = TRUE` in `rob_traffic_light()` prints abbreviated judgement
  codes inside each symbol with automatic black/white contrast.
