# Day 17: Two different systems meet
# Thimbril + Concentrica

# Packages ----------------------------------------------------------------

library(tidyverse)
library(ggforce)
library(PrettyCols)


# Parameters --------------------------------------------------------------

n <- 6
nC <- 10
r <- 0.4
max_jitter <- 0.02
colPalette <- c("#53113F", "#6C1A41", "#ABEF07", "#059C59", "#295542")
line_col <- "transparent"
bgCol <- "#5C8797"
s <- 2027


# Create data -------------------------------------------------------------

set.seed(s)
circle_data <- data.frame(
  x = runif(n * nC, 1, n),
  y = rep(1:n, each = nC)
)
circle_data <- circle_data[sample(1:(n * nC)), ] |> 
  as_tibble()

plot_data <- circle_data |>
  mutate(id = row_number()) |>
  group_by(id) |>
  mutate(
    col = list(sample(colPalette, 3)),
    jitter = list(sort(runif(3, , max_jitter)) * sample(c(-1, 1), 3, replace = TRUE)),
    r1 = runif(1, r, r),
    r2 = runif(1, 0.27, 0.35),
    r3 = runif(1, 0.20, 0.27)
  ) |>
  ungroup() |>
  unnest_wider(col, names_sep = "") |>
  unnest_wider(jitter, names_sep = "")

xmin <- circle_data |> 
  group_by(y) |> 
  summarise(xmin = min(x)) |> 
  arrange(y) |> 
  pull(xmin)
xmax <- circle_data |> 
  group_by(y) |> 
  summarise(xmax = max(x)) |> 
  arrange(y) |> 
  pull(xmax)

rect_data <- data.frame(
  xmin = xmin,
  xmax = xmax,
  ymin = (1:n) - r,
  ymax = (1:n) + r,
  col = sample(new_palette, n)
)


# Plot --------------------------------------------------------------------

ggplot(data = plot_data) +
  geom_rect(
    data = rect_data,
    mapping = aes(
      xmin = xmin, xmax = xmax,
      ymin = ymin, ymax = ymax,
      fill = col
    ),
    colour = "transparent",
    alpha = 0.5
  ) +
  ggforce::geom_circle(
    mapping = ggplot2::aes(x0 = x + jitter1, y0 = y, r = r1, fill = col1),
    colour = line_col
  ) +
  ggforce::geom_circle(
    mapping = ggplot2::aes(x0 = x + jitter2, y0 = y, r = r2, fill = col2),
    colour = line_col
  ) +
  ggforce::geom_circle(
    mapping = ggplot2::aes(x0 = x + jitter3, y0 = y, r = r3, fill = col3),
    colour = line_col
  ) +
  scale_x_continuous(limits = c(1 - r, n + r)) +
  scale_y_continuous(limits = c(1 - r, n + r)) +
  scale_fill_identity() +
  coord_fixed() +
  theme_void() +
  theme(
    plot.background = element_rect(
      fill = bgCol, colour = bgCol
    )
  ) -> p


# Save --------------------------------------------------------------------

ggplot2::ggsave("2027/day-17/day-17.png", p, height = 4, width = 4, bg = bgCol)


