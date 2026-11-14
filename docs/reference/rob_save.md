# Save a robview plot to file

Saves any ggplot2 or patchwork object produced by robview to PNG, JPEG,
TIFF, SVG, PDF, or EPS. For Word (`.docx`) and PDF reports see
[`rob_report`](https://abuawwadmhmd-art.github.io/robview/reference/rob_report.md).

## Usage

``` r
rob_save(plot, filename, width = 9, height = 6, dpi = 300L, bg = "white", ...)
```

## Arguments

- plot:

  A `ggplot` or `patchwork` object.

- filename:

  Character. Output file path. The file extension determines the format:
  `.png`, `.jpg`/`.jpeg`, `.tiff`, `.svg` (requires the svglite
  package), `.pdf`, or `.eps`.

- width:

  Numeric. Width in inches. Default `9`.

- height:

  Numeric. Height in inches. Default `6`.

- dpi:

  Integer. Resolution for raster formats. Default `300`.

- bg:

  Character. Background colour. Default `"white"`.

- ...:

  Additional arguments passed to
  [`ggplot2::ggsave`](https://ggplot2.tidyverse.org/reference/ggsave.html).

## Value

Invisibly returns `filename`.

## Examples

``` r
p <- rob_summary(data_rob2, tool = "ROB2", quiet = TRUE)
out_png <- tempfile(fileext = ".png")
rob_save(p, out_png, width = 6, height = 4, dpi = 72)
#> ✔ Saved: C:\Users\abuaw\AppData\Local\Temp\RtmpI7sQBN\file75f413c24e91.png
unlink(out_png)
```
