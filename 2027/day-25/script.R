# Day 25: Airport carpets

library(tidyverse)
library(grid)

n_x <- 5
n_y <- 5
n_lines <- 5
line_col <- "#90A955"
bg_col <- "#132A13"


pts <- seq(0, 1, length.out = n_lines + 1)[2:(n_lines + 1)]

plot_data <- data.frame(
  s = pts
) |>
  mutate(
    fill = if_else(s == min(pts), line_col, bg_col)
  ) |>
  arrange(desc(s))

grid_data <- expand.grid(
  x = 1:n_x,
  y = 1:n_y
)

ggplot(
  data = grid_data
) +
  # top left
  geom_rect(
    data = plot_data,
    mapping = aes(
      xmin = 0, xmax = s,
      ymin = 2 - s, ymax = 2,
      fill = fill
    ),
    colour = line_col
  ) +
  # bottom left
  geom_rect(
    data = plot_data,
    mapping = aes(
      xmin = 1 - s, xmax = 1,
      ymin = 1 - s, ymax = 1,
      fill = fill
    ),
    colour = line_col
  ) +
  # bottom right
  geom_rect(
    data = plot_data,
    mapping = aes(
      xmin = 2 - s, xmax = 2,
      ymin = 0, ymax = s,
      fill = fill
    ),
    colour = line_col
  ) +
  # top right
  geom_rect(
    data = plot_data,
    mapping = aes(
      xmin = 1, xmax = 1 + s,
      ymin = 1, ymax = 1 + s,
      fill = fill
    ),
    colour = line_col
  ) +
  # shading
  geom_rect(
    data = slice_max(plot_data, s),
    mapping = aes(
      xmin = 1 - s, xmax = 1,
      ymin = 1 - s, ymax = 1
    ),
    fill = linearGradient(c("transparent", alpha(line_col, 0.2)),
      default.units = "snpc"
    ),
    colour = line_col
  ) +
  geom_rect(
    data = slice_max(plot_data, s),
    mapping = aes(
      xmin = 1, xmax = 1 + s,
      ymin = 1, ymax = 1 + s
    ),
    fill = linearGradient(c(alpha(line_col, 0.2), "transparent"),
      default.units = "snpc"
    ),
    colour = line_col
  ) +
  facet_grid(y ~ x) +
  scale_fill_identity() +
  coord_fixed(expand = FALSE) +
  theme_void() +
  theme(
    strip.text = element_blank(),
    panel.spacing = unit(0, "lines")
  ) -> p

ggsave(
  filename = "2027/day-25/day-25.png", p,
  width = 4, height = 4, bg = bg_col
)
