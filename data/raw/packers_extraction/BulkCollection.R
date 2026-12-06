
library(tidyverse)
library(pdftools)
library(stringr)

# Function to extract the Packers' starting offensive line
extract_packers_ol <- function(file_path) {
  
  page <- pdftools::pdf_data(file_path)[[1]]
  
  # Locate the Green Bay Packers heading
  heading <- page %>%
    filter(
      text %in% c("Green", "Bay", "Packers"),
      y >= 150, y <= 350
    ) %>%
    group_by(y) %>%
    summarise(
      heading = paste(text, collapse = " "),
      heading_x = mean(x),
      .groups = "drop"
    ) %>%
    filter(str_detect(heading, "Green Bay Packers"))
  
  if (nrow(heading) == 0) {
    stop("Packers heading not found")
  }
  
  heading_y <- heading$y[1]
  heading_x <- heading$heading_x[1]
  
  # Find the Packers' corresponding Offense heading
  offense_header <- page %>%
    filter(
      text == "Offense",
      y > heading_y,
      y <= heading_y + 20,
      x < heading_x
    ) %>%
    arrange(desc(x))
  
  if (nrow(offense_header) == 0) {
    stop("Packers offense column not found")
  }
  
  offense_x <- offense_header$x[1]
  offense_y <- offense_header$y[1]
  
  # Extract offensive line position labels
  positions <- page %>%
    filter(
      x >= offense_x - 60,
      x < offense_x - 20,
      y > offense_y,
      y <= offense_y + 110,
      text %in% c("LT", "LG", "C", "RG", "RT")
    ) %>%
    select(y, position = text)
  
  # Extract player names and jersey numbers
  players <- page %>%
    filter(
      x >= offense_x - 20,
      x < offense_x + 40,
      y > offense_y,
      y <= offense_y + 110
    ) %>%
    group_by(y) %>%
    summarise(
      jersey_number = {
        v <- text[str_detect(text, "^\\d{1,2}$")]
        if (length(v)) as.integer(v[1]) else NA_integer_
      },
      player_name = {
        v <- text[str_detect(text, "\\.")]
        if (length(v)) v[1] else NA_character_
      },
      .groups = "drop"
    )
  
  # Match players with their positions
  result <- positions %>%
    left_join(players, by = "y") %>%
    arrange(match(position, c("LT", "LG", "C", "RG", "RT"))) %>%
    mutate(source_file = basename(file_path))
  
  return(result)
}

# Find all gamebook PDFs in the folder
pdf_files <- list.files(
  "data/raw/nfl_official",
  pattern = "\\.pdf$",
  full.names = TRUE,
  recursive = TRUE
)

# Extract every available PDF
all_packers_lineups <- map_dfr(
  pdf_files,
  function(file) {
    tryCatch(
      extract_packers_ol(file),
      error = function(e) {
        message("Skipped ", basename(file), ": ", e$message)
        tibble()
      }
    )
  }
)

# Save the extracted data
write_csv(
  all_packers_lineups,
  "data/processed/packers_offensive_lineups.csv"
)

print(all_packers_lineups)
