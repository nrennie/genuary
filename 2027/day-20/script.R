# Day 20: ASCII
# Photo input
# Pixelate
# Plot with symbols

img_path <- file.path("2027", "day-20", "lily.jpg")
chars <- c(".", "-", "+", "=", "*", "%", "#", "@", "$", "&")
rescale <- 50
text_col <- "black"
bg_col <- "white"

sysfonts::font_add_google("Special Elite")
showtext::showtext_auto()
showtext::showtext_opts(dpi = 300)

# Read image
img <- imager::load.image(img_path)
img <- imager::resize(img, round(imager::width(img) / rescale), round(imager::height(img) / rescale))
img <- imager::grayscale(imager::rm.alpha(img))
m <- as.matrix(img)
colnames(m) <- seq_len(ncol(m))
rownames(m) <- seq_len(nrow(m))

# Process image
m_df <- m |>
  tibble::as_tibble() |>
  dplyr::mutate(x = dplyr::row_number()) |>
  tidyr::pivot_longer(-.data$x, names_to = "y") |>
  dplyr::mutate(y = as.numeric(.data$y))

chars_map <- data.frame(
  value = rev(seq_len(length(chars))),
  value_letter = chars
)

plot_df <- m_df |>
  dplyr::mutate(value = dplyr::ntile(.data$value, n = length(chars))) |>
  dplyr::left_join(chars_map, by = "value") |>
  tidyr::drop_na()

# Plot
ggplot2::ggplot() +
  ggplot2::geom_text(
    data = plot_df,
    mapping = ggplot2::aes(x = .data$x, y = .data$y, label = .data$value_letter),
    family = "Special Elite",
    colour = text_col,
    size = 2.5
  ) +
  ggplot2::scale_y_reverse() +
  ggplot2::coord_fixed(expand = FALSE, clip = "off") +
  ggplot2::theme_void() +
  ggplot2::theme(
    plot.margin = ggplot2::margin(5, 5, 5, 5),
    plot.background = ggplot2::element_rect(
      fill = bg_col,
      colour = bg_col
    ),
    panel.background = ggplot2::element_rect(
      fill = bg_col,
      colour = bg_col
    )
  )


# Save
ggplot2::ggsave("2027/day-20/day-20.png", height = 4, width = 4, bg = bg_col)
