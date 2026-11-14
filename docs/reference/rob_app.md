# Launch the robview Shiny app

Opens the interactive robview web application in your default browser.
The app allows you to upload or enter risk-of-bias data, edit it inline,
generate publication-quality plots, and export figures or reports.

## Usage

``` r
rob_app(launch.browser = TRUE, port = NULL)
```

## Arguments

- launch.browser:

  Logical. Open in the system browser? Default `TRUE`. Set to `FALSE` to
  open in the RStudio viewer pane.

- port:

  Integer. Port to run the app on. Default `NULL` (auto-assign).

## Value

Invisibly launches the Shiny app. Does not return a value.

## Examples

``` r
if (interactive()) {
  rob_app()
}
```
