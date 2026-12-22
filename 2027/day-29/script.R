library(tibble)
library(dplyr)
library(tidyr)
library(stringr)
library(ggplot2)
library(showtext)

bg_col <- "grey10"
col_palette <- c("#413C58", "#D1495B", "#EDAE49", "#00798C", "#003D5B")
text_col <- "grey90"
text_family <- "mono"
text_size <- 4
border <- 0
s <- 1234

showtext_auto()

raw_data <- readLines("2027/day-29/script.R")

max_n <- max(nchar(raw_data))
raw_data <- tolower(raw_data)
raw_data <- stringr::str_pad(raw_data, max_n, side = "right")
raw_data <- stringr::str_split_fixed(raw_data, "", n = max_n)
colnames(raw_data) <- seq_len(max_n)
raw_data <- tibble::as_tibble(raw_data)

# set colours
set.seed(s)
unique_chars <- unique(unlist(raw_data))
unique_chars <- c(unique_chars[unique_chars %in% letters], 0:9)
plot_cols <- tibble::tibble(
  value = unique_chars,
  fill_col = sample(
    grDevices::colorRampPalette(col_palette)(length(unique_chars))
  )
)

# plot data
plot_data <- raw_data |>
  dplyr::mutate(y = dplyr::row_number(), .before = 1) |>
  tidyr::pivot_longer(
    cols = -y,
    names_to = "x",
    values_to = "value"
  ) |>
  dplyr::mutate(x = as.numeric(x)) |>
  dplyr::left_join(plot_cols, by = "value") |>
  dplyr::mutate(fill_col = tidyr::replace_na(fill_col, bg_col))

# plot
ggplot() +
  geom_tile(
    data = plot_data,
    mapping = aes(x = x, y = y, fill = fill_col),
    height = 0.9,
    width = 0.8
  ) +
  geom_text(
    data = dplyr::filter(plot_data, !(value %in% c(letters, 0:9))),
    mapping = aes(x = x, y = y, label = value),
    colour = text_col,
    size = text_size,
    family = text_family
  ) +
  scale_y_reverse() +
  scale_fill_identity() +
  theme_void() +
  theme(
    plot.background = element_rect(fill = bg_col, colour = bg_col),
    panel.background = element_rect(fill = bg_col, colour = bg_col),
    plot.margin = margin(border, border, border, border, unit = "in")
  ) -> p

ggsave(
  filename = "2027/day-29/day-29.png",
  width = 5, height = 5, bg = bg_col
)
