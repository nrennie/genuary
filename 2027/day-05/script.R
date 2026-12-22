# Day 5: City map
# Contour map of Auckland

# Params
lat <- -36.8485
long <- 174.7635
dist_x <- 3000
dist_y <- 3000
local_crs <- "EPSG:2193"
col_palette <- c("#462255", "#FF8811", "#9DD9D2", "#046E8F", "#D44D5C")
bg_col <- "white"
line_col <- "white"
linewidth <- 0
res <- 15

center_proj <-
  tibble::tibble(lat = lat, long = long) |>
  sf::st_as_sf(coords = c("long", "lat"), crs = 4326) |>
  sf::st_transform(crs = local_crs)

center_coords <- sf::st_coordinates(center_proj)

bbx_proj <- sf::st_bbox(
  c(
    xmin = center_coords[[1, "X"]] - dist_x,
    xmax = center_coords[[1, "X"]] + dist_x,
    ymin = center_coords[[1, "Y"]] - dist_y,
    ymax = center_coords[[1, "Y"]] + dist_y
  ),
  crs = local_crs
)

bbx <-
  bbx_proj |>
  sf::st_as_sfc() |>
  sf::st_transform(crs = 4326) |>
  sf::st_bbox()

xmin <- bbx["xmin"]
xmax <- bbx["xmax"]
ymin <- bbx["ymin"]
ymax <- bbx["ymax"]

# get elevation data
elev_data <- suppressMessages(elevatr::get_elev_raster(
  locations = data.frame(x = c(xmin, xmax), y = c(ymin, ymax)),
  z = 10,
  prj = "EPSG:4326",
  clip = "locations"
))
elev_data_rast <- terra::rast(elev_data)

# get colours
min_val <- terra::minmax(elev_data_rast)[1, 1]
max_val <- terra::minmax(elev_data_rast)[2, 1]
break_vals <- seq(floor(min_val / res) * res, ceiling(max_val / res) * res, by = res)
cols <- grDevices::colorRampPalette(col_palette)(length(break_vals))

# plot
p <- ggplot2::ggplot() +
  tidyterra::geom_spatraster_contour_filled(
    data = elev_data_rast,
    breaks = break_vals
  ) +
  tidyterra::geom_spatraster_contour(
    data = elev_data_rast,
    breaks = break_vals,
    colour = line_col,
    linewidth = linewidth
  ) +
  ggplot2::scale_fill_manual(values = cols) +
  ggplot2::coord_sf(expand = FALSE) +
  ggplot2::theme_void() +
  ggplot2::theme(legend.position = "none",
                 plot.background = ggplot2::element_rect(
                   fill = bg_col, colour = "transparent"
                 ))

# Save
ggplot2::ggsave("2027/day-05/day-05.png", p, height = 4, width = 4, bg = bg)
