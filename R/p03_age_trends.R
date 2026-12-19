# P3. Age at death trends.
# Question: How does the median age at death change by decade?

source(here::here("R", "common.R"))
project <- "p03"

# @step Load the data
# Read the CSV and parse the dates.
burials <- read_burials()

# @step Keep valid ages and deaths with a known date
# Ages outside 0 to 115 and records without a death date are excluded.
valid <- burials |>
  filter(!is.na(date_of_death), !is.na(age), age >= 0, age <= 115)

# @step Summarise age by decade of death
# Group deaths into decades. Decades with fewer than 5 records are dropped.
by_decade <- valid |>
  mutate(decade = floor(year(date_of_death) / 10) * 10) |>
  group_by(decade) |>
  summarise(
    n = n(),
    median_age = median(age),
    q1_age = quantile(age, 0.25),
    q3_age = quantile(age, 0.75),
    .groups = "drop"
  ) |>
  suppress_small()

# @step Draw the median age trend
# The line shows the median age for each decade. The band shows the middle half of ages.
p_trend <- by_decade |>
  ggplot(aes(decade, median_age)) +
  geom_ribbon(aes(ymin = q1_age, ymax = q3_age), fill = "grey90") +
  geom_line(colour = site_colours[["main"]], linewidth = 0.8) +
  geom_point(colour = site_colours[["main"]], size = 2) +
  labs(
    title = "Median age at death by decade",
    subtitle = paste(
      "Band shows the middle half of ages.",
      "Decades with fewer than 5 records are not shown."
    ),
    x = "Decade of death",
    y = "Age"
  ) +
  theme_site()

# @step Save the outputs
# Save the table, the chart, and a summary for the site.
save_table(by_decade, project, "age_by_decade")
save_figure(p_trend, project, "age_trend")

first_decade <- by_decade |> slice_min(decade, n = 1)
last_decade <- by_decade |> slice_max(decade, n = 1)

save_summary(
  list(
    n_decades = nrow(by_decade),
    headline = as.character(glue(
      "Median age at death was {first_decade$median_age} in the {first_decade$decade}s ",
      "and {last_decade$median_age} in the {last_decade$decade}s."
    ))
  ),
  project
)
