## data-raw/make_readme_figures.R
## Regenerates the README figures in man/figures/. Run from the package root
## after any change to the plotting functions.

devtools::load_all()

save_fig <- function(plot, file, height = 4.2) {
  ggplot2::ggsave(file.path("man", "figures", file), plot,
                  width = 8, height = height, dpi = 130, bg = "white",
                  device = ragg::agg_png)
}

save_fig(rob_traffic_light(data_robins_i, tool = "ROBINS-I", overall = TRUE),
         "README-traffic-light.png", height = 5)
save_fig(rob_summary(data_rob2, tool = "ROB2", overall = TRUE),
         "README-summary.png", height = 3.6)
save_fig(rob_nos_star(data_nos_cohort, tool = "NOS-Cohort"),
         "README-nos-star.png")
save_fig(rob_forest(data_rob2_forest, tool = "ROB2", null_value = 0),
         "README-forest.png")
