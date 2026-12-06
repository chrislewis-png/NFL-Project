library(tidyverse)

packers_week1 <- tribble(
  ~season, ~week, ~game_date, ~opponent, ~team, ~position, ~player_name, ~jersey_number,
  2024, 1, "2024-09-06", "Philadelphia Eagles", "Green Bay Packers", "LT", "R.Walker", 63,
  2024, 1, "2024-09-06", "Philadelphia Eagles", "Green Bay Packers", "LG", "E.Jenkins", 74,
  2024, 1, "2024-09-06", "Philadelphia Eagles", "Green Bay Packers", "C", "J.Myers", 71,
  2024, 1, "2024-09-06", "Philadelphia Eagles", "Green Bay Packers", "RG", "S.Rhyan", 75,
  2024, 1, "2024-09-06", "Philadelphia Eagles", "Green Bay Packers", "RT", "Z.Tom", 50
)

write_csv(
  packers_week1,r
  "data/raw/nfl_official/packers_offensive_line_2024_week1.csv"
)

file.exists("data/raw/nfl_official/packers_offensive_line_2024_week1.csv")
