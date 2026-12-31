library(tidyverse)
library(glue)

# load data
books <- readr::read_csv("2027/day-01/data/Reading.csv")

# data wrangling
books_data <- books |>
  filter(Status == "read") |>
  select(start_date = Start, end_date = End, pages = Pages) |>
  mutate(
    start_date = dmy(start_date),
    end_date = dmy(end_date),
    start_year = year(start_date),
    end_year = year(end_date),
    raw_start_date = start_date,
    raw_end_date = end_date,
    days_to_read = as.numeric(raw_end_date - raw_start_date, unit = "days")
  ) |>
  filter(
    start_year %in% 2021:2026,
    end_year %in% 2021:2026
  ) |>
  mutate(
    start_date = ymd(glue("1900/{month(start_date)}/{mday(start_date)}")),
    end_date = ymd(glue("1900/{month(end_date)}/{mday(end_date)}")),
    col_start_year = as.character(start_year)
  )

multi_year1 <- books_data |>
  filter(
    start_year != end_year
  ) |>
  mutate(
    end_date = ymd("19001231")
  )

multi_year2 <- books_data |>
  filter(
    start_year != end_year
  ) |>
  mutate(
    start_date = ymd("19000101"),
    start_year = start_year + 1
  )

plot_data <- books_data |>
  filter(
    start_year == end_year
  ) |>
  rbind(multi_year1) |>
  rbind(multi_year2) |>
  mutate(
    y_start = start_year - 2020,
    width = as.numeric(end_date - start_date, unit = "days"),
    start_year = as.character(start_year),
    start_day = lubridate::yday(start_date)
  ) |>
  arrange(desc(days_to_read))

# save to file
readr::write_csv(plot_data, "2027/day-01/data/data.csv")


# Screenshot --------------------------------------------------------------

webshot2::webshot(
  url = "http://127.0.0.1:3000/2027/day-01/index.html",
  file = "2027/day-01/day-01.png",
  selector = "#chart",
  expand = c(8, 8, 8, 8),
  quiet = TRUE,
  delay = 3,
  zoom = 4,
  vwidth = 1000,
  vheight = 1000,
)
