# Burial Records: Master File

Status: Metadata reviewed. Data not downloaded.
Last updated: 2026-12-19

This file records the source, the data structure, the project ideas, the decisions, and the progress. Update this file after each step.

## 1. Source

| Item | Value |
|---|---|
| Dataset name | Burial Records |
| Portal | City of Winnipeg Open Data |
| Dataset ID | iibp-28fx |
| Dataset page | https://data.winnipeg.ca/Cemeteries/Burial-Records/iibp-28fx/about_data |
| Metadata endpoint | https://data.winnipeg.ca/api/views/iibp-28fx.json |
| Description | Locations of all deceased interred in City of Winnipeg managed cemeteries (Brookside Cemetery, St. Vital Cemetery, Transcona Cemetery) |
| Owner department | Planning, Property & Development |
| Category | Cemeteries |
| License | Canada Open Government Licence - Winnipeg |
| Created | 2016-01-29 |
| Last data update | 2026-12-19 09:29 UTC |
| Update frequency | As required |
| Row count | Not in metadata. Count after download. |

## 2. Data structure

One row is one interment record. The metadata has no field descriptions. Check every definition against the data.

| # | Field name | Label | Type | Notes |
|---|---|---|---|---|
| 1 | last_name | Last Name | text | |
| 2 | first_name | First Name | text | |
| 3 | middle_name | Middle Name | text | |
| 4 | maiden_name | Maiden Name | text | Check how often it is filled. |
| 5 | age | Age | number | Metadata does not say if this is age at death. Confirm. |
| 6 | burial_order | Burial Order # | text | Stored as text, not number. Check if it restarts each year. |
| 7 | cemetery | Cemetery | text | Expected values: Brookside, St. Vital, Transcona. Verify. |
| 8 | section_lot_grave | Section-Lot-Grave | text | Combined code. Split into parts after the format is confirmed. |
| 9 | date_of_death | Date of Death | calendar_date | |
| 10 | date_of_burial | Date of Burial | calendar_date | |
| 11 | id | ID | text | Record ID. Check that every value is unique. |

## 3. What the data does not contain

- Sex or gender
- Cause of death
- Place of birth, residence, or postal code
- Population counts (needed to calculate rates)
- Map coordinates for graves

Effect on the analysis:

- Results are counts, not rates. Rates need population data, for example from Statistics Canada.
- Sex-specific analysis is not possible from this dataset.
- Do not infer sex from first names.

## 4. Privacy and reuse rules

- Records name deceased people. Do not publish individual names in any output.
- Publish aggregates only. Proposed rule: hide any cell with fewer than 5 records.
- Keep the raw data file out of git. Add the data folder to `.gitignore` before the download.
- The licence allows reuse with attribution. Confirm the exact wording on the licence page before publishing.

## 5. Project ideas

| ID | Project | Question | Fields used | Effort | Status |
|---|---|---|---|---|---|
| P5 | Data quality audit | Are there missing ages, duplicate IDs, or burial dates before death dates? | all | Low | Script written (R/p05_data_quality.R). Waiting for data. |
| P1 | Monthly counts | When do deaths and burials peak across the year? | date_of_death, date_of_burial | Low | Script written (R/p01_monthly_counts.R). Waiting for data. |
| P2 | Cemetery profiles | How do volume and age at death differ by cemetery? | cemetery, age | Low | Script written (R/p02_cemetery_profiles.R). Waiting for data. |
| P3 | Age at death trends | How does the median age at death change by decade? | age, date_of_death | Low to medium | Script written (R/p03_age_trends.R). Waiting for data. |
| P4 | Death-to-burial lag | How many days pass between death and burial, and why do some take longer? | date_of_death, date_of_burial | Low | Script written (R/p04_burial_lag.R). Waiting for data. |
| P6 | Section occupancy | How full is each section? | section_lot_grave, cemetery | Medium | Not started |
| P7 | Name trends (aggregates only) | How do common given names and maiden name use change by decade? | first_name, maiden_name | Medium | Not started. Needs privacy review first. |
| P8 | Vital statistics rates | What are age-specific death rates per year? | age, date_of_death, population data | Medium to high | Not started. Needs population data. |
| P9 | Dashboard | Can one page show P1 to P4 results? | outputs of P1 to P4 | Medium | Not started |
| P11 | Burials per population | How do burial counts change relative to city population? | date_of_burial; City population by year | Low | Not started |
| P12 | Burial age vs census age | Does the burial age mix differ from the census age structure? | age; Census population by age | Low to medium | Not started. Census years differ. |
| P13 | Cemetery access map | How do roads, cycling routes, and parks serve each cemetery? | cemetery location; Road Network; Cycling Network; Parks | Medium | Not started. Needs cemetery coordinates. |
| P14 | Burial surges and health events | Do burial peaks match health protection events? | date_of_death, date_of_burial; Health Protection Reports | Medium | Not started |
| P15 | Seasonal burials and weather | Do winter months show more burials? | monthly counts; weather data (not in City catalog) | Medium | Not started |
| P16 | Cemetery neighbourhood context | What is the census context near each cemetery? | cemetery location; Census tables; Neighbourhoods | Medium | Not started. Context only, not residence. |
| P10 | Genealogy (family links) | Can records be grouped into likely families? | last_name, maiden_name, section_lot_grave, dates, age | Medium to high | TBD. To be reconsidered. Privacy rule must be reviewed first. |

Suggested weekend order:

1. Saturday morning: P5 (data quality). This sets the rules for every other project.
2. Saturday afternoon: P1 and P2.
3. Sunday: P3 and P4, then P9 as a static dashboard.
4. Stretch: P8, after population data is added.

## 5a. Related City of Winnipeg datasets

Source: City of Winnipeg open data catalog, 237 datasets for the domain data.winnipeg.ca. The catalog lists descriptions only. Open each dataset's metadata before use.

| Dataset | ID | Use | Notes |
|---|---|---|---|
| City Of Winnipeg Population | mhuw-u7yg | Yearly population denominator | Historical and forecast totals |
| Census 2006 - Population By Age | hiqy-dd38 | Age structure for P12 | Census 2001 also available: r66i-4jdm |
| Census 2006 - Total Population By Census Year | bfic-t43j | Area population | Census 2001: b4qk-9amy |
| Parks and Open Space | tx3d-pfxq | Cemetery location and map layer | Metadata checked 2026-12-14. Polygons, names, addresses, neighbourhood, electoral ward, CCA, area. Fields: park_id, park_name, address, location_description, park_category, linear_park_system, district, classification_type, neighbourhood, electoral_ward, cca, water/land/total area (hectares), polygon. Cemetery inclusion is unknown from metadata. Check park_category values after download. |
| Park Asset Inventory | dk7c-zxyd | Cemetery assets | Check coverage |
| Neighbourhoods | 8k6x-xxsy | Map boundaries | |
| Census Boundaries | re9d-6c9j | Map boundaries for census values | |
| Census Values | ckim-fid6 | Census values for map layers | |
| Road Network | ngsx-caav | Access routes for P13 | |
| Cycling Network | kjd9-dvf5 | Access routes for P13 | |
| Addresses | cam2-ii3u | Geocode cemetery addresses | Coordinates for points |
| Cemetery Fees & Charges | vu7d-6w6w | Fee context only | Metadata checked 2026-12-19. Last updated 2026-03-24. Current schedule only, with no history. Fields: id, description, type, fee, unit, category, increased fee, plus French versions. Fees are text, not numbers. No dates, so no price trend is possible. Schedule prevails over the web page. |
| Province of Manitoba - Health Protection Reports - Winnipeg | fxcw-yyy2 | Health events for P14 | |
| Province of Manitoba - Potential COVID-19 Exposures | r4hg-nw9q | Health events for P14 | Exposures are not deaths |
| Higher Poverty Areas From the 2021 Census | ige9-5jxk | Neighbourhood context for P16 | |
| Census 2006 - Income | x4f4-489t | Neighbourhood context for P16 | |

Limits:

- The burial data has no coordinates. Mapping needs cemetery coordinates from another source, such as the Addresses dataset.
- The burial data has no residence. Do not map where people lived.
- Burial counts cover three cemeteries only. They are not all deaths in Winnipeg.
- Census tables for 2001 and 2006 are in the catalog. Confirm whether later census years exist.

## 6. Decisions

| Date | Decision |
|---|---|
| 2026-12-19 | Do not download the data yet. Review metadata first. |
| 2026-12-19 | Publish aggregates only. Do not publish individual names. |
| 2026-12-19 | P10 genealogy is TBD. To be reconsidered. Output would name deceased people, which conflicts with the privacy rule in section 4. |

## 7. Open questions

- Is age the age at death?
- What date range does the data cover?
- How many rows does the dataset contain?
- What format do the date fields and section-lot-grave codes use?
- Does burial order restart each year, or each cemetery?
- Does the dataset cover only the three named cemeteries?
- Are there missing values in age, maiden name, or dates?
- Does Parks and Open Space (tx3d-pfxq) list the three cemeteries as park_category values?
- Should P10 (genealogy) be allowed? This changes the privacy rule in section 4. Decide who may see any family output.

## 8. Progress log

| Date | Step | Result |
|---|---|---|
| 2026-12-19 | Read dataset metadata. No data rows downloaded. | 11 fields. No row count in metadata. |
| 2026-12-19 | Created this master file. | Project ideas P1 to P9 recorded. |
| 2026-12-19 | Added P10 genealogy. | Status TBD. To be reconsidered. |
| 2026-12-19 | Added AGENTS.md rules for R code: tidyverse, renv, here(), set.seed(), suppression of counts below 5. | Rules recorded in AGENTS.md. |
| 2026-12-19 | Wrote R scripts for P1 to P5 and shared helpers in R/common.R. | Scripts lint clean with lintr. Tested on a synthetic fixture outside the repo. No real results yet. |
| 2026-12-19 | Pinned packages with renv (renv.lock). Installed tidyverse core packages individually. | The tidyverse meta-package failed to install because haven would not build on this Mac. |
| 2026-12-19 | Built the site: docs/site/index.html and 15 project pages (standalone HTML, inline CSS, JS, SVG). | Implemented pages show "results pending". Planned pages show status only. |

## 9. Code and site

| Item | Location | Notes |
|---|---|---|
| Shared helpers | `R/common.R` | Reads the data, parses dates, saves outputs. Suppresses counts below 5. |
| Analysis scripts | `R/p01_monthly_counts.R` to `R/p05_data_quality.R` | Each has `# @step` markers for the walkthrough. |
| Site builder | `R/build_site.R` | Writes `docs/site/`. Reads results from `outputs/`. |
| Site styles and script | `R/site/style.css`, `R/site/script.js` | Inlined into each page. |
| Package lock | `renv.lock` | Run `renv::restore()` on a new machine. |
| Lint settings | `.lintr` | Line limit 100. Object usage check off, because packages attach in `common.R`. |
| Test data | Not in the repo | A synthetic fixture was used in the scratchpad. Never publish outputs from it. |

Run order after the download:

1. Save the CSV as `data/raw/burial_records.csv`.
2. Run each `R/p0*.R` script.
3. Run `Rscript R/build_site.R`.

## 10. Next steps

1. Get approval to download the full dataset as a CSV file.
2. Add the raw data folder to `.gitignore`. Store the file there.
3. Run P5, the data quality audit.
4. Update the open questions in section 7 with the answers.
