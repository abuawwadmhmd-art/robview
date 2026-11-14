## data-raw/generate_data.R
## Run this script once to (re)generate the package example datasets.
## Requires: usethis, devtools::load_all() first.

set.seed(2025L)

# ── ROB 2 ─────────────────────────────────────────────────────────────────────
data_rob2 <- data.frame(
  Study   = paste0("Study ", 1:9),
  D1 = c("Low","Low","Some concerns","Low","High","Low","Some concerns","Low","Low"),
  D2 = c("Low","Some concerns","Low","Low","High","Some concerns","Low","Low","Some concerns"),
  D3 = c("Low","Low","Low","Some concerns","High","Low","Low","Low","Low"),
  D4 = c("Low","Low","Some concerns","Low","Low","Low","Low","Some concerns","Low"),
  D5 = c("Low","Low","Low","Some concerns","High","Low","Low","Low","Some concerns"),
  Overall = c("Low","Some concerns","Some concerns","Some concerns","High",
              "Some concerns","Some concerns","Low","Some concerns"),
  Weight  = c(14.3, 12.1, 9.8, 11.5, 7.2, 13.6, 10.4, 12.9, 8.2),
  stringsAsFactors = FALSE
)

# ── ROBINS-I (Version 2 domain order: Nov 2024) ───────────────────────────────
data_robins_i <- data.frame(
  Study = paste0("Study ", 1:7),
  D1 = c("Low","Moderate","Low","Low","Critical","Serious","Low"),
  D2 = c("Low","Low","Low","Moderate","Serious","Low","Low"),        # Classification (was D3 in 2016 tool)
  D3 = c("Low","Low","Moderate","Low","Serious","Low","Low"),        # Selection (was D2 in 2016 tool)
  D4 = c("Low","Low","Low","Low","Serious","Moderate","Low"),
  D5 = c("Low","Moderate","Low","Low","Critical","Low","Low"),
  D6 = c("Low","Low","Moderate","Low","Serious","Low","Low"),
  D7 = c("Low","Low","Low","Moderate","Serious","Low","Low"),
  Overall = c("Low","Moderate","Moderate","Moderate","Critical","Serious","Low"),
  Weight  = c(12.4, 10.8, 11.2, 9.5, 6.1, 13.3, 14.1),
  stringsAsFactors = FALSE
)
names(data_robins_i)[2:8] <- c(
  "D1: Confounding",
  "D2: Classification of interventions",
  "D3: Selection of participants",
  "D4: Deviations from intended interventions",
  "D5: Missing data",
  "D6: Measurement of outcomes",
  "D7: Selection of reported results"
)

# ── ROBINS-E ──────────────────────────────────────────────────────────────────
data_robins_e <- data.frame(
  Study = paste0("Study ", 1:7),
  # ROBINS-E scale: Low / Some concerns / High / Very high (Higgins et al. 2024)
  `D1: Confounding`                            = c("Low","Some concerns","Low","Low","Very high","High","Low"),
  `D2: Measurement of the exposure`            = c("Low","Low","Low","Some concerns","High","Low","Low"),
  `D3: Selection of participants`              = c("Low","Low","Some concerns","Low","High","Low","Low"),
  `D4: Post-exposure interventions`            = c("Low","Low","Low","Low","High","Some concerns","Low"),
  `D5: Missing data`                           = c("Low","Some concerns","Low","Low","Very high","Low","Low"),
  `D6: Measurement of the outcome`             = c("Low","Low","Some concerns","Low","High","Low","Low"),
  `D7: Selection of the reported result`       = c("Low","Low","Low","Some concerns","High","Low","Low"),
  Overall                                      = c("Low","Some concerns","Some concerns","Some concerns","Very high","High","Low"),
  Weight                                       = c(11.0, 10.5, 12.0, 9.0, 5.5, 14.0, 13.5),
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# ── QUADAS-2 (with applicability columns) ─────────────────────────────────────
data_quadas2 <- data.frame(
  Study = paste0("Study ", 1:6),
  `D1: Patient selection`  = c("Low","Low","High","Low","Unclear","Low"),
  `D2: Index test`         = c("Low","Unclear","Low","Low","High","Low"),
  `D3: Reference standard` = c("Low","Low","Low","Unclear","High","Low"),
  `D4: Flow and timing`    = c("Low","Low","Unclear","Low","High","Unclear"),
  `A1: Patient selection`  = c("Low","Low","High","Low","Unclear","Low"),
  `A2: Index test`         = c("Low","Unclear","Low","Low","High","Low"),
  `A3: Reference standard` = c("Low","Low","Low","Unclear","Unclear","Low"),
  Overall                  = c("Low","Unclear","High","Unclear","High","Unclear"),
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# ── QUADAS-C ──────────────────────────────────────────────────────────────────
data_quadas_c <- data.frame(
  Study = paste0("Study ", 1:5),
  `D1: Patient selection` = c("Low","Low","High","Unclear","Low"),
  `D2: Index test(s)`     = c("Low","Unclear","Low","High","Low"),
  `D3: Reference standard`= c("Low","Low","Unclear","Low","Low"),
  `D4: Flow and timing`   = c("Low","Unclear","Low","Low","Unclear"),
  `D5: Comparative design`= c("Low","Unclear","High","High","Low"),
  Overall                 = c("Low","Unclear","High","High","Unclear"),
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# ── QUIPS ─────────────────────────────────────────────────────────────────────
data_quips <- data.frame(
  Study = paste0("Study ", 1:8),
  `D1: Study participation`               = c("Low","Low","Moderate","Low","High","Low","Low","Moderate"),
  `D2: Study attrition`                   = c("Low","Moderate","Low","Low","High","Low","Moderate","Low"),
  `D3: Prognostic factor measurement`     = c("Low","Low","Low","Moderate","High","Low","Low","Low"),
  `D4: Outcome measurement`               = c("Low","Low","Moderate","Low","High","Moderate","Low","Low"),
  `D5: Study confounding`                 = c("Moderate","Low","High","Low","High","Low","Low","Moderate"),
  `D6: Statistical analysis and reporting`= c("Low","Low","Low","Low","High","Low","Low","Low"),
  Overall = c("Low","Low","Moderate","Low","High","Moderate","Low","Moderate"),
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# ── ROBIS ─────────────────────────────────────────────────────────────────────
data_robis <- data.frame(
  Study = paste0("Review ", 1:6),
  `D1: Study eligibility criteria`          = c("Low","Low","High","Low","Unclear","Low"),
  `D2: Identification and selection of studies` = c("Low","Unclear","Low","Low","High","Low"),
  `D3: Data collection and study appraisal` = c("Low","Low","Low","Unclear","High","Low"),
  `D4: Synthesis and findings`              = c("Low","Unclear","High","Low","High","Unclear"),
  Overall = c("Low","Unclear","High","Unclear","High","Unclear"),
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# ── PROBAST ───────────────────────────────────────────────────────────────────
data_probast <- data.frame(
  Study = paste0("Model ", 1:6),
  `D1: Participants` = c("Low","Low","High","Low","Unclear","Low"),
  `D2: Predictors`   = c("Low","Unclear","Low","Low","High","Low"),
  `D3: Outcome`      = c("Low","Low","High","Unclear","High","Low"),
  `D4: Analysis`     = c("High","High","High","High","High","Unclear"),
  Overall            = c("High","High","High","High","High","Unclear"),
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# ── NOS Cohort (integer star counts) ─────────────────────────────────────────
data_nos_cohort <- data.frame(
  Study         = c("Adams 2015","Burke 2016","Castle 2017","Dixon 2018",
                    "Evans 2019","Foster 2020","Green 2021","Harris 2022","Ibarra 2023"),
  Selection     = c(4L, 3L, 3L, 2L, 4L, 3L, 4L, 3L, 4L),
  Comparability = c(2L, 2L, 1L, 1L, 2L, 1L, 2L, 2L, 1L),
  Outcome       = c(3L, 2L, 2L, 1L, 3L, 2L, 3L, 2L, 2L),
  stringsAsFactors = FALSE
)

# ── NOS Case-Control ──────────────────────────────────────────────────────────
data_nos_cc <- data.frame(
  Study         = c("Allen 2015","Baker 2016","Chen 2017","Davis 2018",
                    "Evans 2019","Fisher 2020","Garcia 2021","Hill 2022","Ito 2023"),
  Selection     = c(4L, 3L, 3L, 2L, 4L, 3L, 4L, 3L, 2L),
  Comparability = c(2L, 1L, 2L, 1L, 2L, 2L, 1L, 2L, 1L),
  Exposure      = c(3L, 3L, 2L, 1L, 3L, 2L, 2L, 3L, 2L),
  stringsAsFactors = FALSE
)

# ── NOS Cross-Sectional ───────────────────────────────────────────────────────
data_nos_cs <- data.frame(
  Study         = c("Aoki 2015","Basso 2016","Croft 2017","Duarte 2018",
                    "Endo 2019","Faber 2020","Gomes 2021","Huang 2022","Irwin 2023"),
  Sample        = c(5L, 4L, 4L, 3L, 5L, 4L, 5L, 3L, 4L),
  Comparability = c(2L, 2L, 1L, 1L, 2L, 1L, 2L, 2L, 1L),
  Outcome       = c(2L, 1L, 2L, 1L, 2L, 1L, 1L, 2L, 2L),
  stringsAsFactors = FALSE
)

# ── GRADE ─────────────────────────────────────────────────────────────────────
data_grade <- data.frame(
  Study = paste0("Outcome ", 1:6),
  # Domains: seriousness of concern. Overall: certainty, starting at High
  # and downgraded one level per "Serious", two per "Very serious".
  `Risk of bias`    = c("Not serious","Serious","Serious","Not serious","Not serious","Very serious"),
  Inconsistency     = c("Not serious","Not serious","Serious","Not serious","Very serious","Not serious"),
  Indirectness      = c("Not serious","Not serious","Not serious","Serious","Not serious","Not serious"),
  Imprecision       = c("Not serious","Not serious","Not serious","Not serious","Not serious","Not serious"),
  `Publication bias`= c("Not serious","Not serious","Not serious","Not serious","Serious","Not serious"),
  Overall           = c("High","Moderate","Low","Moderate","Very low","Low"),
  Weight            = c(20, 18, 14, 16, 15, 17),
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# ── ROB2 Forest (effect estimates + ROB) ─────────────────────────────────────
set.seed(123L)
data_rob2_forest <- data.frame(
  Study    = paste0("Study ", 1:9),
  Effect   = c(-0.45, 0.12, -0.88, 0.33, -1.20, -0.05, 0.67, -0.34, 0.21),
  CI_lower = c(-0.95, -0.38, -1.45, -0.18, -1.85, -0.55, 0.10, -0.85, -0.30),
  CI_upper = c( 0.05,  0.62, -0.31,  0.84, -0.55,  0.45, 1.24,  0.17,  0.72),
  Weight   = c(14.3, 12.1, 9.8, 11.5, 7.2, 13.6, 10.4, 12.9, 8.2),
  D1 = c("Low","Low","Some concerns","Low","High","Low","Some concerns","Low","Low"),
  D2 = c("Low","Some concerns","Low","Low","High","Some concerns","Low","Low","Some concerns"),
  D3 = c("Low","Low","Low","Some concerns","High","Low","Low","Low","Low"),
  D4 = c("Low","Low","Some concerns","Low","Low","Low","Low","Some concerns","Low"),
  D5 = c("Low","Low","Low","Some concerns","High","Low","Low","Low","Some concerns"),
  Overall = c("Low","Some concerns","Some concerns","Some concerns","High",
              "Some concerns","Some concerns","Low","Some concerns"),
  stringsAsFactors = FALSE
)

# ── Save all ──────────────────────────────────────────────────────────────────
usethis::use_data(
  data_rob2,
  data_robins_i,
  data_robins_e,
  data_quadas2,
  data_quadas_c,
  data_quips,
  data_robis,
  data_probast,
  data_nos_cohort,
  data_nos_cc,
  data_nos_cs,
  data_grade,
  data_rob2_forest,
  overwrite = TRUE,
  compress  = "xz"
)

message("All example datasets generated and saved to data/.")
