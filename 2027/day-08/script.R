library(tidyverse)

col_palette <- PrettyCols::prettycols("Fun")
n_x <- 9
n_y <- 5
bg_col <- "grey95"

bg <- data.frame(
  x = c(-1.1, 1.1, 1.1, -1.1, -1.1),
  y = c(-3.1, -3.1, 1.1, 1.1, -3.1),
  group = "bg"
)

top <- data.frame(
  x = c(0, 1, 0, -1, 0),
  y = c(-1, 0, 1, 0, -1),
  group = "top"
)

left_side <- data.frame(
  x = c(0, -1, -1, 0, 0),
  y = c(-1, 0, -2, -3, -1),
  group = "left"
)

right_side <- data.frame(
  x = c(0, 1, 1, 0, 0),
  y = c(-1, 0, -2, -3, -1),
  group = "right"
)

all_data <- bind_rows(
  bg, top, left_side, right_side
)

plot_data <- usefunc::rep_df(
  all_data, n_x * n_y
) |>
  as_tibble() |>
  mutate(
    facet = rep(1:(n_x * n_y), each = 20)
  ) |>
  group_by(facet) |>
  mutate(
    colour = sample(col_palette, n_distinct(group))
    [match(group, unique(group))]
  ) |>
  ungroup() |>
  mutate(
    group = factor(group, levels = c("bg", "right", "left", "top"))
  ) |>
  arrange(group)

ggplot() +
  geom_polygon(
    data = plot_data,
    mapping = aes(x = x, y = y, fill = colour, group = group)
  ) +
  scale_fill_identity() +
  facet_wrap(~facet, nrow = n_y, ncol = n_x) +
  coord_fixed(expand = FALSE) +
  theme_void() +
  theme(
    legend.position = "none",
    strip.text = element_blank(),
    plot.margin = margin(5, 5, 5, 5),
    panel.spacing = unit(0.2, "lines")
  ) -> p

# Save
ggplot2::ggsave("2027/day-08/day-08.png", p, height = 4, width = 4, bg = bg_col)
