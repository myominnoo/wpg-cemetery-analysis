# P5. Data quality audit.
# Question: Are there missing ages, duplicate IDs, or burial dates before death dates?

source(here::here("R", "common.R"))
project <- "p05"

# @step Load the data
# Read the CSV and parse the dates. Every later step uses this one table.
burials <- read_burials()

# @step Count blank values by field
# A field with many blanks needs a note in the master file before analysis.
n_rows <- nrow(burials)
missing_by_field <- burials |>
  summarise(across(everything(), \(x) sum(is.na(x)))) |>
  pivot_longer(everything(), names_to = "field", values_to = "missing") |>
  mutate(share_missing = round(missing / n_rows, 4)) |>
  arrange(desc(missing))

# @step Check for duplicate record IDs
# Each interment should have one ID. Count the rows that share an ID with another row.
duplicate_ids <- burials |>
  count(id, name = "n") |>
  filter(n > 1)

# @step Check burial dates and ages
# A burial cannot come before the death. An age outside 0 to 115 is probably an entry error.
date_problems <- burials |>
  filter(!is.na(date_of_death), !is.na(date_of_burial)) |>
  filter(date_of_burial < date_of_death)

age_problems <- burials |>
  filter(!is.na(age), age < 0 | age > 115)

# @step Summarise the checks
# Put every check in one table, with the count and the share of rows flagged.
checks <- tibble(
  check = c(
    "Rows sharing an ID",
    "Burial before death",
    "Age outside 0 to 115",
    "Missing cemetery"
  ),
  flagged = c(
    sum(burials$id %in% duplicate_ids$id),
    nrow(date_problems),
    nrow(age_problems),
    sum(is.na(burials$cemetery))
  )
) |>
  mutate(share = round(flagged / n_rows, 4))

# @step Draw the blank-value chart
# Bars show the share of blank values in each field, so gaps are easy to compare.
p_missing <- missing_by_field |>
  mutate(field = fct_reorder(field, share_missing)) |>
  ggplot(aes(share_missing, field)) +
  geom_col(fill = site_colours[["main"]]) +
  scale_x_continuous(labels = scales::percent) +
  labs(
    title = "Share of blank values by field",
    x = "Share of rows",
    y = NULL
  ) +
  theme_site()

# @step Save the outputs
# Write the tables, the chart, and a summary file. The site builder reads these files.
save_table(missing_by_field, project, "missing_by_field")
save_table(checks, project, "checks")
save_figure(p_missing, project, "missing_by_field", height = 3.5)

save_summary(
  list(
    n_rows = n_rows,
    n_duplicate_id_rows = sum(burials$id %in% duplicate_ids$id),
    n_burial_before_death = nrow(date_problems),
    n_age_outside_range = nrow(age_problems),
    headline = glue(
      "{format(n_rows, big.mark = ',')} records checked. ",
      "{nrow(date_problems)} burial dates fall before the death date."
    )
  ),
  project
)
