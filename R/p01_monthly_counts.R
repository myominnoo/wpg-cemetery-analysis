# P1. Monthly counts.
# Question: When do deaths and burials peak across the year?

source(here::here("R", "common.R"))
project <- "p01"

# @step Load the data
# Read the CSV and parse the dates.
burials <- read_burials()

# @step Count deaths and burials by year and month
# A record counts in the month of its death and again in the month of its burial.
monthly <- bind_rows(
  burials |>
    filter(!is.na(date_of_death)) |>
    transmute(event = "Death", year = year(date_of_death), month = month(date_of_death)),
  burials |>
    filter(!is.na(date_of_burial)) |>
    transmute(event = "Burial", year = year(date_of_burial), month = month(date_of_burial))
) |>
  count(event, year, month, name = "n")

# @step Build the seasonal profile
# Fill months with no records with zero, then average over the years.
# An average shows the typical month, not one unusual year.
seasonal <- monthly |>
  complete(event, year, month = 1:12, fill = list(n = 0)) |>
  group_by(event, month) |>
  summarise(mean_per_year = mean(n), .groups = "drop") |>
  mutate(month_label = month(month, label = TRUE, abbr = TRUE))

# @step Find the peak month for each event
# slice_max() keeps the single highest month for each event.
peaks <- seasonal |>
  group_by(event) |>
  slice_max(mean_per_year, n = 1, with_ties = FALSE) |>
  ungroup()

# @step Draw the seasonal chart
# One line per event. The x axis is the calendar month.
p_season <- seasonal |>
  ggplot(aes(month_label, mean_per_year, colour = event, group = event)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2) +
  scale_colour_manual(
    values = c(Death = site_colours[["main"]], Burial = site_colours[["alt"]])
  ) +
  labs(
    title = "Average records per month",
    subtitle = "Mean for each calendar month, across all years",
    x = NULL,
    y = "Records per month",
    colour = NULL
  ) +
  theme_site()

# @step Save the outputs
# Suppress small monthly cells before saving the table. Save the chart and a summary.
save_table(suppress_small(monthly), project, "monthly_counts")
save_table(seasonal, project, "seasonal_profile")
save_figure(p_season, project, "seasonal_profile")

death_peak <- peaks |> filter(event == "Death")
burial_peak <- peaks |> filter(event == "Burial")

save_summary(
  list(
    n_deaths = sum(monthly$n[monthly$event == "Death"]),
    n_burials = sum(monthly$n[monthly$event == "Burial"]),
    headline = as.character(glue(
      "Deaths peak in {death_peak$month_label} ",
      "(mean {round(death_peak$mean_per_year, 1)} records per year). ",
      "Burials peak in {burial_peak$month_label} ",
      "(mean {round(burial_peak$mean_per_year, 1)} records per year)."
    ))
  ),
  project
)
