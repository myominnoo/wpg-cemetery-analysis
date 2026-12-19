# P2. Cemetery profiles.
# Question: How do volume and age at death differ by cemetery?

source(here::here("R", "common.R"))
project <- "p02"

# @step Load the data
# Read the CSV and parse the dates. Age is assumed to be age at death. Confirm this.
burials <- read_burials()

# @step Summarise each cemetery
# Count records and describe the age at death for each cemetery.
# Ages outside 0 to 115 are excluded from the age summary.
by_cemetery <- burials |>
  mutate(age_valid = if_else(age >= 0 & age <= 115, age, NA_real_)) |>
  group_by(cemetery) |>
  summarise(
    n = n(),
    n_age_known = sum(!is.na(age_valid)),
    median_age = median(age_valid, na.rm = TRUE),
    q1_age = quantile(age_valid, 0.25, na.rm = TRUE),
    q3_age = quantile(age_valid, 0.75, na.rm = TRUE),
    .groups = "drop"
  ) |>
  arrange(desc(n))

# @step Count records per year by cemetery
# Group deaths by year of death. Years with fewer than 5 records per cemetery are dropped.
yearly_volume <- burials |>
  filter(!is.na(date_of_death)) |>
  count(cemetery, year = year(date_of_death), name = "n") |>
  suppress_small()

# @step Draw the age distribution chart
# Box plots show the middle half of ages and the median for each cemetery.
p_age <- burials |>
  mutate(age_valid = if_else(age >= 0 & age <= 115, age, NA_real_)) |>
  filter(!is.na(age_valid)) |>
  ggplot(aes(fct_reorder(cemetery, age_valid, .fun = median), age_valid)) +
  geom_boxplot(fill = "grey92", colour = site_colours[["main"]], outlier.alpha = 0.2) +
  coord_flip() +
  labs(
    title = "Age at death by cemetery",
    subtitle = "Box shows the middle half of ages. Line shows the median.",
    x = NULL,
    y = "Age"
  ) +
  theme_site()

# @step Draw the yearly volume chart
# One line per cemetery, by year of death.
p_volume <- yearly_volume |>
  ggplot(aes(year, n, colour = cemetery)) +
  geom_line(linewidth = 0.7) +
  labs(
    title = "Records per year by cemetery",
    subtitle = "Year of death. Years with fewer than 5 records are not shown.",
    x = NULL,
    y = "Records",
    colour = NULL
  ) +
  theme_site()

# @step Save the outputs
# Save the tables, both charts, and a summary for the site.
save_table(by_cemetery, project, "cemetery_summary")
save_table(yearly_volume, project, "yearly_volume")
save_figure(p_age, project, "age_by_cemetery", height = 3)
save_figure(p_volume, project, "yearly_volume")

largest <- by_cemetery |> slice_head(n = 1)

save_summary(
  list(
    n_cemeteries = nrow(by_cemetery),
    headline = as.character(glue(
      "{largest$cemetery} has the most records ({format(largest$n, big.mark = ',')}). ",
      "Median age at death ranges from {round(min(by_cemetery$median_age, na.rm = TRUE), 1)} ",
      "to {round(max(by_cemetery$median_age, na.rm = TRUE), 1)} across cemeteries."
    ))
  ),
  project
)
