library(tidyverse)

# 1. NFL Standings
standings <- read_csv(
  "data/raw/nfl_official/nfl_standings_2021_2025.csv"
)

# 2. Football Database Passing Statistics
passing <- read_csv(
  "data/raw/football_database/footballdb_passing.csv"
)

# 3. Packers Schedule
packers_schedule <- read_csv(
  "data/raw/espn/packers_schedule_2021_2025.csv"
)

# Inspect dimensions and column names
dim(standings)
names(standings)
head(standings)

dim(passing)
names(passing)
head(passing)

dim(packers_schedule)
names(packers_schedule)
head(packers_schedule)



sort(unique(standings$nfl_team))
sort(unique(passing$team))