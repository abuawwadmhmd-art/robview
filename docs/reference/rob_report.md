# Generate a Word or PDF risk-of-bias report

Creates a formatted multi-section report containing a summary bar chart
and a traffic-light plot, plus a star plot for Newcastle-Ottawa Scale
tools. Word output requires the officer and flextable packages.

## Usage

``` r
rob_report(
  data,
  tool = "ROB2",
  output_file,
  output_format = NULL,
  title = "Risk-of-Bias Assessment Report",
  author = "",
  date = format(Sys.Date(), "%d %B %Y"),
  overall = FALSE,
  weighted = TRUE,
  colour = "cochrane",
  quiet = FALSE
)
```

## Arguments

- data:

  Data frame (see
  [`rob_summary`](https://abuawwadmhmd-art.github.io/robview/reference/rob_summary.md)).

- tool:

  Assessment tool name.

- output_file:

  Character. Output path (required; there is no default). Extension
  determines format: `.docx` for Word, `.pdf` for PDF.

- output_format:

  Character. Override format detection: `"docx"` or `"pdf"`. If `NULL`
  (default) the format is inferred from the extension of `output_file`.

- title:

  Character. Report title.

- author:

  Character. Author name.

- date:

  Character. Date string. Defaults to today.

- overall:

  Logical. Include Overall domain. Default `FALSE`.

- weighted:

  Logical. Use weighted summary chart. Default `TRUE`.

- colour:

  Colour palette. Default `"cochrane"`.

- quiet:

  Logical. Suppress messages. Default `FALSE`.

## Value

Invisibly returns `output_file`.

## PDF reports need LaTeX

PDF output requires rmarkdown, Pandoc (included with 'RStudio') and
LaTeX, which is not part of R. If you do not have LaTeX, install the
small 'TinyTeX' distribution once with
[`tinytex::install_tinytex()`](https://rdrr.io/pkg/tinytex/man/install_tinytex.html);
the tinytex package is installed together with rmarkdown. Word output
needs neither.

## Examples

``` r
# \donttest{
if (requireNamespace("officer", quietly = TRUE) &&
    requireNamespace("flextable", quietly = TRUE)) {
  out_docx <- tempfile(fileext = ".docx")
  rob_report(data_rob2, tool = "ROB2", output_file = out_docx,
             title = "RoB Assessment", author = "Me", quiet = TRUE)
  file.exists(out_docx)
  unlink(out_docx)
}
# }
```
