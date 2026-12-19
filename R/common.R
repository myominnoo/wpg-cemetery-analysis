# Shared helpers for the burial records projects.
# Every project script sources this file first.
# here::here() builds paths from the project root, so scripts run from any folder.

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(tibble)
  library(purrr)
  library(readr)
  library(stringr)
  library(forcats)
  library(lubridate)
  library(ggplot2)
  library(glue)
  library(here)
  library(jsonlite)
})

# Counts below this value are suppressed (privacy rule, master file section 4).
min_cell <- 5

# Fields the analysis needs. Names follow the dataset metadata, in lower snake case.
required_fields <- c(
  "last_name", "first_name", "age", "cemetery",
  "section_lot_grave", "date_of_death", "date_of_burial", "id"
)

site_colours <- c(main = "#1f5f73", alt = "#b5651d")

# Paths. Environment variables allow test runs on a fixture file.
burial_csv_path <- function() {
  Sys.getenv("BURIAL_CSV", unset = here("data", "raw", "burial_records.csv"))
}

output_dir <- function(project) {
  base <- Sys.getenv("OUTPUT_DIR", unset = here("outputs"))
  path <- file.path(base, project)
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  path
}

parse_burial_date <- function(x) {
  as_date(parse_date_time(
    x,
    orders = c("Ymd HMS", "Ymd", "mdY HMS", "mdY"),
    quiet = TRUE
  ))
}

read_burials <- function(path = burial_csv_path()) {
  if (!file.exists(path)) {
    stop(
      glue("Data file not found: {path}. Download the dataset first."),
      call. = FALSE
    )
  }

  raw <- read_csv(
    path,
    col_types = cols(.default = col_character()),
    show_col_types = FALSE
  )

  # Turn labels such as "Date of Death" into names such as "date_of_death".
  names(raw) <- names(raw) |>
    str_to_lower() |>
    str_replace_all("[^a-z0-9]+", "_") |>
    str_remove("^_+|_+$")

  missing <- setdiff(required_fields, names(raw))
  if (length(missing) > 0) {
    stop(glue("Missing fields: {paste(missing, collapse = ', ')}"), call. = FALSE)
  }

  raw |>
    mutate(across(where(is.character), \(x) na_if(str_squish(x), ""))) |>
    mutate(
      age = parse_number(age),
      date_of_death = parse_burial_date(date_of_death),
      date_of_burial = parse_burial_date(date_of_burial),
      cemetery = str_to_title(cemetery)
    )
}

# Drop groups whose count is below min_cell.
suppress_small <- function(data, count_col = "n") {
  data |> filter(.data[[count_col]] >= min_cell)
}

theme_site <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      panel.grid.minor = element_blank(),
      plot.title.position = "plot",
      plot.title = element_text(face = "bold"),
      axis.title = element_text(colour = "grey30")
    )
}

save_table <- function(data, project, name) {
  path <- file.path(output_dir(project), paste0(name, ".csv"))
  write_csv(data, path)
  invisible(path)
}

save_figure <- function(plot, project, name, width = 7, height = 4) {
  path <- file.path(output_dir(project), paste0(name, ".svg"))
  ggsave(path, plot = plot, width = width, height = height, device = "svg")
  invisible(path)
}

# Write the key numbers and the headline for the site's summary.
save_summary <- function(values, project) {
  values$run_date <- as.character(Sys.Date())
  values$data_file_md5 <- unname(tools::md5sum(burial_csv_path()))
  path <- file.path(output_dir(project), "summary.json")
  write_json(values, path, pretty = TRUE, auto_unbox = TRUE)
  invisible(path)
}
