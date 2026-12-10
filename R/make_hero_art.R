# =============================================================================
# make_hero_art.R
#
# Draws the drawing beside the bio on the home page: a stylised funnel plot
# (the shape meta-analysts use to look for publication bias) in one colour,
# with the funnel's outline and a pooled-estimate diamond. The dots are
# simulated, not real data; the picture is decoration only.
#
# Writes two files, one per colour scheme (index.qmd shows the right one):
#     images/hero-art-light.svg
#     images/hero-art-dark.svg
#
# Run from the project root:   Rscript R/make_hero_art.R
# Change `seed` for a different arrangement of dots, `n_dots` for more or
# fewer, and the palettes below for other colours (kept flat on purpose: one
# colour, no gradients or glow).
#
# Dependencies: tidyverse and here only.
# =============================================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(here)
})

seed   <- 2026
n_dots <- 240

palettes <- list(
  light = list(dot = "#3E7A4F", line = "#3E7A4F", diamond = "#2F6B41"),
  dark  = list(dot = "#7FC796", line = "#7FC796", diamond = "#7FC796")
)

# ---- Geometry: viewBox 600 x 520 --------------------------------------------
# y runs from high precision (top) to low precision (bottom). Effect sizes are
# spread around 0 with a standard error that grows towards the bottom.
apex_y <- 40; base_y <- 440; centre_x <- 300; px_per_unit <- 140
se_to_y <- function(se) apex_y + (base_y - apex_y) * se
x_of    <- function(effect) centre_x + px_per_unit * effect

set.seed(seed)
dots <- tibble(
  se     = 0.04 + 0.96 * sqrt(runif(n_dots)),        # more small studies than big ones
  effect = rnorm(n_dots, mean = 0, sd = se)
) |>
  # A gentle gap in the lower left: the tell-tale sign of publication bias.
  filter(!(effect < -0.35 & se > 0.55 & runif(n()) < 0.6)) |>
  mutate(x = x_of(effect), y = se_to_y(se),
         r = 2.6 + 8 * (1 - se)^1.5) |>
  filter(x > 8, x < 592)

draw <- function(pal) {
  circles <- dots |>
    mutate(svg = sprintf('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s" fill-opacity="0.55"/>',
                         x, y, r, pal$dot)) |>
    pull(svg)
  half <- 1.96 * px_per_unit   # 95% limits at the bottom of the funnel
  c(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 520" aria-hidden="true">',
    # Funnel outline and the vertical line at the pooled effect.
    sprintf('<path d="M %.1f %.1f L %.1f %.1f L %.1f %.1f" fill="none" stroke="%s" stroke-opacity="0.45" stroke-width="1.5" stroke-dasharray="5 6"/>',
            x_of(0) - half, base_y, x_of(0), apex_y - 20, x_of(0) + half, base_y, pal$line),
    sprintf('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="%s" stroke-opacity="0.35" stroke-width="1.5"/>',
            x_of(0), apex_y - 20, x_of(0), base_y + 30, pal$line),
    circles,
    # Pooled estimate as a diamond under the funnel.
    sprintf('<path d="M %.1f 482 L %.1f 470 L %.1f 482 L %.1f 494 Z" fill="%s"/>',
            x_of(0) - 34, x_of(0), x_of(0) + 34, x_of(0), pal$diamond),
    '</svg>'
  )
}

iwalk(palettes, \(pal, name) write_lines(draw(pal), here("images", str_c("hero-art-", name, ".svg"))))
message("Wrote images/hero-art-light.svg and images/hero-art-dark.svg")
