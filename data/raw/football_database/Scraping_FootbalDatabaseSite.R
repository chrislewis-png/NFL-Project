# -----------------------------------------
# SOURCE 2: THE FOOTBALL DATABASE
# METHOD: WEB SCRAPING
# -----------------------------------------

# Load packages
library(tidyverse)
library(rvest)
library(httr)
library(janitor)
library(pdftools)
library(stringr)
library(jsonlite)

scrape_footballdb <- function(season) {
  
  url <- paste0(
    "https://www.footballdb.com/statistics/nfl/",
    "team-stats/offense-passing/",
    season,
    "/regular-season"
  )
  
  # Read webpage
  page <- read_html(url)
  
  # Extract tables
  tables <- page %>%
    html_elements("table") %>%
    map(~ html_table(.x, fill = TRUE))
  
  # Find table containing passing statistics
  passing_table <- keep(
    tables,
    ~ any(str_detect(
      names(.x),
      regex("Team", ignore_case = TRUE)
    )) &&
      any(str_detect(
        names(.x),
        regex("Sack", ignore_case = TRUE)
      ))
  )
  
  if (length(passing_table) == 0) {
    stop(paste(
      "Passing statistics table not found for",
      season
    ))
  }
  
  result <- passing_table[[1]] %>%
    clean_names() %>%
    mutate(season = season)
  
  return(result)
}

# Scrape all seasons
footballdb_data <- map_dfr(seasons, function(year) {
  
  message("Scraping The Football Database: ", year)
  
  result <- scrape_footballdb(year)
  
  Sys.sleep(3)
  
  result
})

# Save raw data
write_csv(
  footballdb_data,
  "data/raw/football_database/footballdb_passing.csv"
)


