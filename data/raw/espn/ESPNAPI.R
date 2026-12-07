
# ==========================================
# ISA 401 NFL PROJECT
# SOURCE 2: ESPN API - PACKERS SCHEDULE
# Seasons: 2021-2025
# ==========================================


# 1. LOAD PACKAGES

library(tidyverse)
library(rvest)
library(httr)
library(janitor)
library(pdftools)
library(stringr)
library(jsonlite)



# 2. FUNCTION TO IDENTIFY TEAM ABBREVIATIONS

get_team_abbreviation <- function(competitor) {
  
  team_info <- competitor[["team"]]
  
  if (is.list(team_info) &&
      "abbreviation" %in% names(team_info)) {
    
    return(team_info[["abbreviation"]])
    
  } else {
    
    return(NA_character_)
    
  }
}


# 3. FUNCTION TO RETRIEVE PACKERS GAMES FOR ONE SEASON

get_packers_schedule <- function(season) {
  
  all_games <- list()
  
  # Retrieve each regular-season week
  for (week in 1:18) {
    
    message("Retrieving ", season, " Week ", week)
    
    response <- GET(
      "https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard",
      query = list(
        dates = season,
        seasontype = 2,
        week = week
      ),
      timeout(30)
    )
    
    # Skip unsuccessful requests
    if (status_code(response) != 200) {
      warning("Request failed: ", season, " Week ", week)
      next
    }
    
    # Extract API response
    data <- fromJSON(
      content(response, as = "text", encoding = "UTF-8"),
      simplifyVector = FALSE
    )
    
    games <- data$events
    
    if (is.null(games)) {
      next
    }
    
    # Keep only games involving Green Bay
    packers_games <- keep(games, function(game) {
      
      competitors <- game$competitions[[1]]$competitors
      
      any(map_chr(
        competitors,
        get_team_abbreviation
      ) == "GB", na.rm = TRUE)
      
    })
    
    # Add Packers games to collection
    all_games <- c(all_games, packers_games)
    
    Sys.sleep(0.5)
  }
  
  
  # 4. CONVERT GAMES INTO A CLEAN TABLE
  
  schedule <- map_dfr(all_games, function(game) {
    
    competitors <- game$competitions[[1]]$competitors
    
    abbreviations <- map_chr(
      competitors,
      get_team_abbreviation
    )
    
    # Identify the opposing team
    opponent_index <- which(
      !is.na(abbreviations) & abbreviations != "GB"
    )
    
    if (length(opponent_index) == 0) {
      return(NULL)
    }
    
    opponent_info <- competitors[[opponent_index[1]]][["team"]]
    
    # Safely retrieve opponent information
    opponent_name <- opponent_info[["displayName"]]
    
    opponent_abbreviation <- get_team_abbreviation(
      competitors[[opponent_index[1]]]
    )
    
    tibble(
      game_id = game[["id"]],
      season = game[["season"]][["year"]],
      week = game[["week"]][["number"]],
      game_date = game[["date"]],
      matchup = game[["name"]],
      opponent = opponent_name,
      opponent_abbreviation = opponent_abbreviation
    )
    
  })
  
  return(schedule)
  
}


# 5. TEST THE FUNCTION WITH 2024

packers_2024 <- get_packers_schedule(2024)

print(packers_2024)


# 6. CHECK THE RESULTS

nrow(packers_2024)

count(packers_2024, season)

sum(duplicated(packers_2024$game_id))

# Expected: approximately 17 regular-season games

  
  return(schedule)
}


packers_2024 <- get_packers_schedule(2024)

print(packers_2024)


seasons <- 2021:2025

packers_all_seasons <- map_dfr(seasons, function(year) {
  
  message("Collecting Packers schedule for ", year)
  
  get_packers_schedule(year)
  
})

count(packers_all_seasons, season)
sum(duplicated(packers_all_seasons$game_id))

write_csv(
  packers_all_seasons,
  "data/raw/espn/packers_schedule_2021_2025.csv"
)
