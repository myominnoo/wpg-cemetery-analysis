# P4. Death-to-burial lag.
# Question: How many days pass between death and burial, and does this change over time?

source(here::here("R", "common.R"))
project <- "p04"

# @step Load the data
# Read the CSV and parse the dates.
burials <- read_burials()

# @step Calculate the lag in days
# The lag is the burial date minus the death date. Negative lags are errors and are removed here.
lag_all <- burials |>
  filter(!is.na(date_of_death), !is.na(date_of_burial)) |>
  mutate(lag_days = as.numeric(date_of_burial - date_of_death))

n_negative <- sum(lag_all$lag_days < 0)
lag <- lag_all |> filter(lag_days >= 0)

# @step Summarise the lag by year of burial
# Show the median and the 90th percentile for each year. Drop years with fewer than 5 records.
by_year <- lag |>
  mutate(year = year(date_of_burial)) |>
  group_by(year) |>
  summarise(
    n = n(),
    median_lag = median(lag_days),
    p90_lag = quantile(lag_days, 0.9, names = FALSE),
    .groups = "drop"
  ) |>
  suppress_small()

# @step Draw the lag distribution
# Show lags up to one year. Longer lags are counted in the summary but not drawn.
p_hist <- lag |>
  filter(lag_days <= 365) |>
  ggplot(aes(lag_days)) +
  geom_histogram(binwidth = 7, fill = site_colours[["main"]], colour = "white") +
  labs(
    title = "Days from death to burial",
    subtitle = "Weekly bins, up to 365 days",
    x = "Days",
    y = "Records"
  ) +
  theme_site()

# @step Draw the yearly trend
# The line shows the median lag for each year of burial.
p_trend <- by_year |>
  ggplot(aes(year, median_lag)) +
  geom_line(colour = site_colours[["main"]], linewidth = 0.8) +
  geom_point(colour = site_colours[["main"]], size = 1.5) +
  labs(
    title = "Median days from death to burial, by year",
    subtitle = "Year of burial. Years with fewer than 5 records are not shown.",
    x = NULL,
    y = "Median days"
  ) +
  theme_site()

# @step Save the outputs
# Save the tables, both charts, and a summary for the site.
save_table(by_year, project, "lag_by_year")
save_figure(p_hist, project, "lag_distribution")
save_figure(p_trend, project, "lag_trend")

overall_median <- median(lag$lag_days)

save_summary(
  list(
    n_with_both_dates = nrow(lag_all),
    n_negative_lag = n_negative,
    headline = as.character(glue(
      "The median time from death to burial is {overall_median} days. ",
      "{n_negative} records have a burial date before the death date and are excluded."
    ))
  ),
  project
)
