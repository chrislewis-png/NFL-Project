library(tidyverse)
library(stringr)

team_names <- c(
  "Arizona Cardinals",
  "Atlanta Falcons",
  "Baltimore Ravens",
  "Buffalo Bills",
  "Carolina Panthers",
  "Chicago Bears",
  "Cincinnati Bengals",
  "Cleveland Browns",
  "Dallas Cowboys",
  "Denver Broncos",
  "Detroit Lions",
  "Green Bay Packers",
  "Houston Texans",
  "Indianapolis Colts",
  "Jacksonville Jaguars",
  "Kansas City Chiefs",
  "Las Vegas Raiders",
  "Los Angeles Chargers",
  "Los Angeles Rams",
  "Miami Dolphins",
  "Minnesota Vikings",
  "New England Patriots",
  "New Orleans Saints",
  "New York Giants",
  "New York Jets",
  "Philadelphia Eagles",
  "Pittsburgh Steelers",
  "San Francisco 49ers",
  "Seattle Seahawks",
  "Tampa Bay Buccaneers",
  "Tennessee Titans",
  "Washington Commanders"
)

# Match the longest team names first
team_pattern <- paste(
  sort(team_names, decreasing = TRUE),
  collapse = "|"
)

# Standardize names from either source
clean_team_name <- function(x) {
  x <- str_squish(x)
  
  # Historical name standardized to Washington Commanders
  x <- str_replace(
    x,
    "^Washington Football Team",
    "Washington Commanders"
  )
  
  str_extract(x, paste0("^(", team_pattern, ")"))
}

standings_clean <- standings %>%
  mutate(team = clean_team_name(nfl_team))

passing_clean <- passing %>%
  mutate(team = clean_team_name(team))

# Check for names that failed to match
standings_clean %>%
  filter(is.na(team)) %>%
  distinct(nfl_team)

passing_clean %>%
  filter(is.na(team)) %>%
  distinct(team)

# Check for duplicate team-season combinations
standings_clean %>%
  count(team, season) %>%
  filter(n > 1)

passing_clean %>%
  count(team, season) %>%
  filter(n > 1)

standings_clean %>%
  anti_join(
    passing_clean,
    by = c("team", "season")
  ) %>%
  select(team, season)

passing_clean %>%
  anti_join(
    standings_clean,
    by = c("team", "season")
  ) %>%
  select(team, season)


# Merge standings and passing statistics
nfl_master <- standings_clean %>%
  left_join(
    passing_clean %>%
      select(
        team, season, gms, att, cmp, yds,
        td, int, sack, loss, net_yds, yds_g
      ),
    by = c("team", "season")
  ) %>%
  mutate(
    sack_rate = sack / (att + sack),
    sacks_per_game = sack / gms,
    passing_yards_per_game = yds / gms,
    points_per_game = pf / gms
  )

# Check the merged dataset
dim(nfl_master)
summary(nfl_master)

# Check for missing values in important variables
nfl_master %>%
  summarise(
    missing_sacks = sum(is.na(sack)),
    missing_attempts = sum(is.na(att)),
    missing_points = sum(is.na(pf)),
    missing_wins = sum(is.na(w))
  )

# Save master dataset
write_csv(
  nfl_master,
  "data/processed/nfl_master_2021_2025.csv"
)
