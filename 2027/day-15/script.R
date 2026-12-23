# Day 15: Sorting

img_path <- file.path("2027", "day-04", "rotorua.jpg")
rescale <- 100

# Function
hex_darkness <- function(hex) {
  rgb <- col2rgb(hex) / 255
  luminance <- 0.299 * rgb[1, ] +
    0.587 * rgb[2, ] +
    0.114 * rgb[3, ]
  output <- 1 - luminance
  return(output)
}

# Read image
img <- imager::load.image(img_path)
img <- imager::resize(img, round(imager::width(img) / rescale), round(imager::height(img) / rescale))
img_mat <- imager::channels(img)
hex_m <- grDevices::rgb(as.matrix(img_mat$c.1), as.matrix(img_mat$c.2), as.matrix(img_mat$c.3))
m <- matrix(hex_m, nrow = nrow(as.matrix(img_mat$c.1)))
colnames(m) <- seq_len(ncol(m))
rownames(m) <- seq_len(nrow(m))

# Process image
colour_df <- m |>
  tibble::as_tibble() |>
  dplyr::mutate(x = dplyr::row_number()) |>
  tidyr::pivot_longer(-.data$x, names_to = "y") |>
  dplyr::mutate(y = as.numeric(.data$y)) |>
  dplyr::mutate(darkness = hex_darkness(value))

plot_df

max(colour_df$x)
max(colour_df$y)

plot_df <- colour_df |>
  arrange(darkness) |>
  mutate(
    x = rep(1:max(colour_df$x), times = max(colour_df$y)),
    y = rep(1:max(colour_df$y), each = max(colour_df$x))
  )

# Background colour
bg <- grDevices::rgb(mean(as.matrix(img_mat$c.1)), mean(as.matrix(img_mat$c.2)), mean(as.matrix(img_mat$c.3)))

# Plot
ggplot2::ggplot() +
  ggplot2::geom_raster(
    data = plot_df,
    mapping = ggplot2::aes(x = .data$x, y = .data$y, fill = .data$value)
  ) +
  ggplot2::scale_fill_identity() +
  ggplot2::scale_y_reverse() +
  ggplot2::coord_fixed(expand = FALSE) +
  ggplot2::theme_void() -> p

# Save
ggplot2::ggsave("2027/day-15/day-15.png", p, height = 4, width = 4, bg = bg)
