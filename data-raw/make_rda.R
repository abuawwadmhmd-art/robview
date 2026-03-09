#!/usr/bin/env Rscript
# Run this once after installing package dependencies to build .rda files
# from the CSV sources in inst/extdata/
# Usage: Rscript data-raw/make_rda.R

pkg_dir <- normalizePath(file.path(dirname(sys.frame(1)$ofile), ".."),
                         mustWork = FALSE)
if (!nzchar(pkg_dir) || !dir.exists(pkg_dir)) pkg_dir <- "."

ext_dir  <- file.path(pkg_dir, "inst", "extdata")
data_dir <- file.path(pkg_dir, "data")
dir.create(data_dir, showWarnings = FALSE)

csv_files <- list.files(ext_dir, pattern = "\\.csv$", full.names = TRUE)

for (f in csv_files) {
  nm  <- sub("\\.csv$", "", basename(f))
  dat <- read.csv(f, check.names = FALSE, stringsAsFactors = FALSE)
  # coerce integer columns
  for (col in names(dat)) {
    if (all(!is.na(suppressWarnings(as.integer(dat[[col]])))) &&
        is.character(dat[[col]]) &&
        !any(grepl("[^0-9-]", dat[[col]]))) {
      dat[[col]] <- as.integer(dat[[col]])
    }
  }
  assign(nm, dat)
  save(list = nm, file = file.path(data_dir, paste0(nm, ".rda")), compress = "xz")
  message("Saved: ", nm)
}
message("Done. All .rda files written to data/")
