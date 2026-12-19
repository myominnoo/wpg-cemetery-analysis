# Build the project site from the outputs of the analysis scripts.
# Writes docs/site/index.html and one HTML page per project. Each page inlines
# its CSS, JavaScript, and SVG figures, so it needs no other files.
# Run from the project root: Rscript R/build_site.R

source(here::here("R", "common.R"))

site_dir <- Sys.getenv("SITE_DIR", unset = here("docs", "site"))
results_root <- Sys.getenv("OUTPUT_DIR", unset = here("outputs"))
dir.create(site_dir, recursive = TRUE, showWarnings = FALSE)

# One row per project. Implemented projects have a script and results.
projects <- tribble(
  ~key, ~title, ~status, ~question, ~script,
  "p01", "Monthly counts", "Implemented",
  "When do deaths and burials peak across the year?",
  "R/p01_monthly_counts.R",
  "p02", "Cemetery profiles", "Implemented",
  "How do volume and age at death differ by cemetery?",
  "R/p02_cemetery_profiles.R",
  "p03", "Age at death trends", "Implemented",
  "How does the median age at death change by decade?",
  "R/p03_age_trends.R",
  "p04", "Death-to-burial lag", "Implemented",
  "How many days pass between death and burial?",
  "R/p04_burial_lag.R",
  "p05", "Data quality audit", "Implemented",
  "Are there missing ages, duplicate IDs, or burial dates before death dates?",
  "R/p05_data_quality.R",
  "p06", "Section occupancy", "Planned",
  "How full is each section?", "",
  "p07", "Name trends (aggregates only)", "Planned, needs privacy review",
  "How do common given names and maiden name use change by decade?", "",
  "p08", "Vital statistics rates", "Planned, needs population data",
  "What are age-specific death rates per year?", "",
  "p10", "Genealogy (family links)", "TBD, to be reconsidered",
  "Can records be grouped into likely families?", "",
  "p11", "Burials per population", "Planned",
  "How do burial counts change relative to city population?", "",
  "p12", "Burial age vs census age", "Planned",
  "Does the burial age mix differ from the census age structure?", "",
  "p13", "Cemetery access map", "Planned, needs cemetery coordinates",
  "How do roads, cycling routes, and parks serve each cemetery?", "",
  "p14", "Burial surges and health events", "Planned",
  "Do burial peaks match health protection events?", "",
  "p15", "Seasonal burials and weather", "Planned, weather data not in City catalog",
  "Do winter months show more burials?", "",
  "p16", "Cemetery neighbourhood context", "Planned",
  "What is the census context near each cemetery?", ""
)

# Escape text for HTML.
esc <- function(x) {
  str_replace_all(
    as.character(x),
    c("&" = "&amp;", "<" = "&lt;", ">" = "&gt;", "\"" = "&quot;")
  )
}

display_id <- function(key) paste0("P", as.integer(str_sub(key, 2)))

page_name <- function(key, title) {
  slug <- str_to_lower(title) |>
    str_replace_all("[^a-z0-9]+", "-") |>
    str_remove("-$")
  paste0(key, "-", slug, ".html")
}

read_summary <- function(key) {
  path <- file.path(results_root, key, "summary.json")
  if (file.exists(path)) jsonlite::fromJSON(path) else NULL
}

# Read the walkthrough steps from the "# @step" markers in a script.
# Comment lines right after a marker become the prose. The rest is code.
read_steps <- function(script) {
  if (!nzchar(script)) {
    return(tibble())
  }
  lines <- readLines(here(script), warn = FALSE)
  starts <- which(str_detect(lines, "^# @step "))
  if (length(starts) == 0) {
    return(tibble())
  }
  ends <- c(starts[-1] - 1, length(lines))

  map2(starts, ends, \(s, e) {
    block <- lines[s:e]
    body <- block[-1]
    is_prose <- str_detect(body, "^#")
    n_prose <- if (all(is_prose)) length(body) else which(!is_prose)[1] - 1
    tibble(
      title = str_remove(block[1], "^# @step "),
      prose = paste(str_remove(body[seq_len(n_prose)], "^# ?"), collapse = " "),
      code = str_trim(paste(body[-seq_len(n_prose)], collapse = "\n"))
    )
  }) |>
    list_rbind()
}

steps_html <- function(steps, script) {
  if (nrow(steps) == 0) {
    return("<p class=\"pending\">No code yet.</p>")
  }
  parts <- map_chr(seq_len(nrow(steps)), \(i) {
    s <- steps[i, ]
    paste0(
      "<h3>", i, ". ", esc(s$title), "</h3>",
      "<p>", esc(s$prose), "</p>",
      "<pre><code>", esc(s$code), "</code></pre>"
    )
  })
  paste0(
    "<p>Source: <code>", esc(script), "</code>.</p>",
    paste(parts, collapse = "\n")
  )
}

caption_from <- function(path) {
  name <- tools::file_path_sans_ext(basename(path))
  str_to_sentence(str_replace_all(name, "_", " "))
}

table_html <- function(path, max_rows = 25) {
  tbl <- read_csv(path, show_col_types = FALSE)
  body <- tbl |>
    slice_head(n = max_rows) |>
    mutate(across(everything(), \(x) esc(as.character(x))))
  rows <- apply(as.matrix(body), 1, \(r) {
    paste0("<tr>", paste0("<td>", r, "</td>", collapse = ""), "</tr>")
  })
  head <- paste0("<th>", esc(names(tbl)), "</th>", collapse = "")
  paste0(
    "<h3>", esc(caption_from(path)), "</h3>",
    "<div class=\"scroll\"><table><thead><tr>", head, "</tr></thead><tbody>",
    paste(rows, collapse = ""), "</tbody></table></div>"
  )
}

figure_html <- function(path) {
  svg <- paste(readLines(path, warn = FALSE), collapse = "\n") |>
    str_remove("^<\\?xml[^>]*>\\s*")
  paste0(
    "<figure>", svg,
    "<figcaption>", esc(caption_from(path)), "</figcaption></figure>"
  )
}

figures_html <- function(key) {
  dir <- file.path(results_root, key)
  svgs <- list.files(dir, pattern = "\\.svg$", full.names = TRUE)
  csvs <- list.files(dir, pattern = "\\.csv$", full.names = TRUE)
  if (length(svgs) == 0 && length(csvs) == 0) {
    return(paste0(
      "<p class=\"pending\">No figures or tables yet. ",
      "Results appear after the script runs on the data.</p>"
    ))
  }
  paste(c(map_chr(svgs, figure_html), map_chr(csvs, table_html)), collapse = "\n")
}

summary_html <- function(row, summary) {
  if (row$status != "Implemented") {
    return("<p class=\"pending\">Status: planned. No analysis yet.</p>")
  }
  if (is.null(summary)) {
    return(paste0(
      "<p class=\"pending\">Results pending. Run <code>", esc(row$script),
      "</code> after the data download.</p>"
    ))
  }
  paste0(
    "<p class=\"headline\">", esc(summary$headline), "</p>",
    "<p class=\"pending\">Interpretation: to be written after review.</p>"
  )
}

footer_html <- function(script = "") {
  code <- if (nzchar(script)) paste0(" Code: <code>", esc(script), "</code>.") else ""
  paste0(
    "<footer><p>Data: City of Winnipeg Open Data, dataset iibp-28fx ",
    "(Canada Open Government Licence - Winnipeg).", code, "</p>",
    "<p>Built ", Sys.Date(), " with R ", esc(getRversion()), ".</p></footer>"
  )
}

wrap_page <- function(title, body) {
  css <- paste(readLines(here("R", "site", "style.css"), warn = FALSE), collapse = "\n")
  js <- paste(readLines(here("R", "site", "script.js"), warn = FALSE), collapse = "\n")
  paste0(
    "<!doctype html>\n<html lang=\"en\">\n<head>\n",
    "<meta charset=\"utf-8\">\n",
    "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\n",
    "<title>", esc(title), " | Burial Records</title>\n",
    "<style>\n", css, "\n</style>\n</head>\n<body>\n<main>\n",
    body,
    "\n</main>\n<script>\n", js, "\n</script>\n</body>\n</html>\n"
  )
}

project_page <- function(row) {
  summary <- read_summary(row$key)
  steps <- read_steps(row$script)
  figures <- if (row$status == "Implemented") {
    figures_html(row$key)
  } else {
    "<p class=\"pending\">Not yet analysed.</p>"
  }
  body <- paste0(
    "<nav><a href=\"index.html\">&larr; All projects</a></nav>\n",
    "<header><p class=\"kicker\">", display_id(row$key), " &middot; ",
    esc(row$status), "</p>",
    "<h1>", esc(row$title), "</h1>",
    "<p class=\"lede\">", esc(row$question), "</p></header>\n",
    "<section><h2>Executive summary</h2>", summary_html(row, summary), "</section>\n",
    "<section><h2>Figures and tables</h2>", figures, "</section>\n",
    "<section><h2>Code walkthrough</h2>", steps_html(steps, row$script), "</section>\n",
    footer_html(row$script)
  )
  wrap_page(paste(display_id(row$key), row$title), body)
}

index_page <- function() {
  summary <- read_summary("p05")
  data_status <- if (is.null(summary)) {
    "Data not yet analysed. Results appear after the scripts run on the downloaded data."
  } else {
    paste0(summary$headline, " Run date: ", summary$run_date, ".")
  }
  items <- pmap_chr(projects, \(key, title, status, question, script) {
    paste0(
      "<li><a href=\"", page_name(key, title), "\">",
      display_id(key), " &middot; ", esc(title), "</a>",
      "<br><span class=\"lede\">", esc(question), "</span>",
      "<br><small>", esc(status), "</small></li>"
    )
  })
  body <- paste0(
    "<header><p class=\"kicker\">Winnipeg cemeteries</p>",
    "<h1>Burial records analysis</h1>",
    "<p class=\"lede\">Counts, trends, and data checks for the City of Winnipeg ",
    "burial records.</p></header>\n",
    "<section><h2>Data status</h2><p>", esc(data_status), "</p>",
    "<p class=\"pending\">Aggregates only. Individual names are not published.</p>",
    "</section>\n",
    "<section><h2>Projects</h2><ul class=\"plain\">",
    paste(items, collapse = ""),
    "<li>P9 &middot; Dashboard<br><span class=\"lede\">",
    "Summary of the implemented projects.</span><br><small>This page</small></li>",
    "</ul></section>\n",
    footer_html()
  )
  wrap_page("Burial records analysis", body)
}

write_html <- function(html, file) {
  writeLines(html, file.path(site_dir, file), useBytes = TRUE)
}

write_html(index_page(), "index.html")
walk(seq_len(nrow(projects)), \(i) {
  row <- projects[i, ]
  write_html(project_page(row), page_name(row$key, row$title))
})

message(glue("Wrote index.html and {nrow(projects)} project pages to {site_dir}"))
