# Agent instructions

## Communication standard

Always refer to the `asd-ste100` skill (`.claude/skills/asd-ste100/SKILL.md`) for all communications. This applies to chat replies, commit messages, pull request descriptions, issue comments, code comments, documents, and reports that you write in this repository.

## Analysis code

Write all R code with the tidyverse, in every project. Use dplyr, tidyr, readr, purrr, stringr, forcats, lubridate, and ggplot2. Use the native pipe `|>`. Follow the tidyverse style guide. Format with styler and check with lintr.

For reproducibility and credibility:

- Each script runs from top to bottom in a new R session.
- Build paths with `here::here()`. Do not write absolute paths.
- Keep raw data in `data/raw/`. Do not commit it.
- Write results to `outputs/<project>/`.
- Call `set.seed()` before any random step.
- Pin package versions with renv. Commit `renv.lock`.
- Start each walkthrough step with `# @step <title>`, followed by a short comment. The site builder reads these markers.
- Suppress counts below 5, as the privacy rule in `docs/burial-records-master.md` requires.
