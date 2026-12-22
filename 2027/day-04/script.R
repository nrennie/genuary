# Day 4: Pointillism
# Photo input
# Pixelate
# Extract minimal colours
# Plot as circles with slight jitter

img_path <- file.path("2027", "day-04", "rotorua.jpg")
rescale <- 50
jitter <- 0.2

# Read image
img <- imager::load.image(img_path)
img <- imager::resize(img, round(imager::width(img) / rescale), round(imager::height(img) / rescale))
img_mat <- imager::channels(img)
hex_m <- grDevices::rgb(as.matrix(img_mat$c.1), as.matrix(img_mat$c.2), as.matrix(img_mat$c.3))
m <- matrix(hex_m, nrow = nrow(as.matrix(img_mat$c.1)))
colnames(m) <- seq_len(ncol(m))
rownames(m) <- seq_len(nrow(m))

# Process image
set.seed(0401)
plot_df <- m |>
  tibble::as_tibble() |>
  dplyr::mutate(x = dplyr::row_number()) |>
  tidyr::pivot_longer(-.data$x, names_to = "y") |>
  dplyr::mutate(y = as.numeric(.data$y)) |> 
  dplyr::rowwise() |> 
  dplyr::mutate(r = runif(1, 0.5, 0.6),
                x = x + runif(1, -jitter, jitter),
                y = y + runif(1, -jitter, jitter)) |> 
  dplyr::ungroup()

# Background colour
bg <- grDevices::rgb(mean(as.matrix(img_mat$c.1)), mean(as.matrix(img_mat$c.2)), mean(as.matrix(img_mat$c.3)))

# Randomise
plot_df <- dplyr::slice_sample(plot_df, n = nrow(plot_df))

# Plot
ggplot2::ggplot() +
  ggforce::geom_circle(
    data = plot_df,
    mapping = ggplot2::aes(x0 = .data$x, y0 = .data$y, r = .data$r, fill = .data$value),
    linewidth = 0,
    colour = "transparent"
  ) +
  ggplot2::scale_fill_identity() +
  ggplot2::scale_y_reverse() +
  ggplot2::coord_fixed(expand = FALSE) +
  ggplot2::theme_void() -> p

# Save
ggplot2::ggsave("2027/day-04/day-04.png", p, height = 4, width = 4, bg = bg)
