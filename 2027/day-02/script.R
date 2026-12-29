library(tidyverse)

bg_col <- "white"
col_palette <- c("#F75C03", "#D90368", "#04A777", "#820263", "#F4E409")
border <- 0.1
s <- 2027

raw_data <- tibble(
  date = paste0("01/01/", 1900:2100),
) |> 
  mutate(
    date = dmy(date),
    last_two = str_sub(date, 3),
    days_since = as.numeric(date - as.Date("1900-01-01")),
    days_since = str_pad(days_since, width = max(nchar(days_since)), side = "left", pad = "0")
  ) |> 
  unite(
    "x", c(date, last_two, days_since),
    sep = " "
  ) |> 
  pull(x)

max_n <- max(nchar(raw_data))
raw_data <- tolower(raw_data)
raw_data <- stringr::str_split_fixed(raw_data, "", n = max_n)
colnames(raw_data) <- seq_len(max_n)
raw_data <- tibble::as_tibble(raw_data)

set.seed(s)
unique_chars <- unique(unlist(raw_data))
unique_chars <- c(0:9)
plot_cols <- tibble::tibble(
  value = as.character(unique_chars),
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
    height = 1,
    width = 0.9
  ) +
  scale_y_reverse() +
  scale_fill_identity() +
  coord_cartesian(expand = FALSE) +
  theme_void() +
  theme(
    plot.background = element_rect(fill = bg_col, colour = bg_col),
    panel.background = element_rect(fill = bg_col, colour = bg_col),
    plot.margin = margin(border, border, border, border, unit = "in")
  ) -> p

ggsave(
  filename = "2027/day-02/day-02.png",
  width = 5, height = 5, bg = bg_col
)
