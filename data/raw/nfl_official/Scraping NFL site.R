# -----------------------------------------
# NFL PROJECT: DATA ACQUISITION
# -----------------------------------------


# Load packages
library(tidyverse)
library(rvest)
library(httr)
library(janitor)
library(pdftools)
library(stringr)

# Seasons to collect
seasons <- 2021:2025

# Create folders if they don't already exist
dir.create("data/raw/pro_football_reference",
           recursive = TRUE, showWarnings = FALSE)

dir.create("data/raw/football_database",
           recursive = TRUE, showWarnings = FALSE)

dir.create("data/raw/nfl_official",
           recursive = TRUE, showWarnings = FALSE)

dir.create("data/processed",
           recursive = TRUE, showWarnings = FALSE)


# Scrape all NFL seasons
nfl_standings <- purrr::map_dfr(seasons, function(year) {
  
  message("Scraping NFL standings for: ", year)
  
  result <- scrape_nfl_standings(year)
  
  # Pause between requests
  Sys.sleep(3)
  
  result
})

# Save combined data
write_csv(
  nfl_standings,
  "data/raw/nfl_official/nfl_standings_2021_2025.csv"
)


# Verify Data

# Check number of rows and columns
dim(nfl_standings)

# Check seasons collected
unique(nfl_standings$season)

# Count teams per season
nfl_standings %>%
  count(season)

# Inspect the dataset
head(nfl_standings)