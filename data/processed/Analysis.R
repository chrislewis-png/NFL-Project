packers_analysis <- nfl_master %>%
  filter(team == "Green Bay Packers") %>%
  select(
    season,
    w, l,
    sack,
    sack_rate,
    passing_yards_per_game,
    points_per_game,
    pct
  ) %>%
  arrange(season)

print(packers_analysis)

league_average <- nfl_master %>%
  group_by(season) %>%
  summarise(
    sack_rate = mean(sack_rate),
    passing_yards_per_game = mean(passing_yards_per_game),
    points_per_game = mean(points_per_game),
    pct = mean(pct),
    .groups = "drop"
  ) %>%
  mutate(team = "NFL Average")

packers_comparison <- nfl_master %>%
  filter(team == "Green Bay Packers") %>%
  select(
    season,
    sack_rate,
    passing_yards_per_game,
    points_per_game,
    pct
  ) %>%
  mutate(team = "Green Bay Packers") %>%
  bind_rows(league_average)

print(packers_comparison)


ggplot(packers_comparison,
       aes(x = season, y = sack_rate,
           color = team, group = team)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  scale_y_continuous(labels = scales::percent_format()) +
  scale_x_continuous(breaks = 2021:2025) +
  labs(
    title = "Packers Pass Protection vs. NFL Average",
    subtitle = "Sack Rate, 2021–2025",
    x = "Season",
    y = "Sack Rate",
    color = ""
  ) +
  theme_minimal()


packers_trend <- ggplot(
  packers_analysis,
  aes(x = season, y = sack_rate)
) +
  geom_line(linewidth = 1.2, color = "darkgreen") +
  geom_point(size = 3, color = "darkgreen") +
  scale_y_continuous(labels = scales::percent_format()) +
  scale_x_continuous(breaks = 2021:2025) +
  labs(
    title = "Green Bay Packers Pass Protection",
    subtitle = "Sack Rate, 2021–2025",
    x = "Season",
    y = "Sack Rate"
  ) +
  theme_minimal()

packers_trend



ggplot(
  packers_analysis,
  aes(x = season, y = points_per_game)
) +
  geom_line(linewidth = 1.2, color = "darkgreen") +
  geom_point(size = 3, color = "darkgreen") +
  scale_x_continuous(breaks = 2021:2025) +
  labs(
    title = "Green Bay Packers Offensive Scoring",
    subtitle = "Points Per Game, 2021–2025",
    x = "Season",
    y = "Points Per Game"
  ) +
  theme_minimal()


packers_lineup_changes <- packers_lineups %>%
  arrange(season) %>%
  mutate(
    positions_changed = if_else(
      row_number() == 1,
      NA_integer_,
      as.integer(
        (LT != lag(LT)) +
          (LG != lag(LG)) +
          (C != lag(C)) +
          (RG != lag(RG)) +
          (RT != lag(RT))
      )
    ),
    returning_starters = 5 - positions_changed
  )

print(packers_lineup_changes)


packers_final_analysis <- packers_lineup_changes %>%
  left_join(
    packers_analysis %>%
      select(
        season,
        sack_rate,
        passing_yards_per_game,
        points_per_game,
        pct
      ),
    by = "season"
  )

print(packers_final_analysis)


ggplot(
  packers_final_analysis %>% filter(!is.na(returning_starters)),
  aes(x = returning_starters, y = sack_rate)
) +
  geom_point(size = 4) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_y_continuous(labels = scales::percent_format()) +
  scale_x_continuous(breaks = 1:5) +
  labs(
    title = "Offensive Line Continuity and Pass Protection",
    subtitle = "Green Bay Packers, 2022–2025",
    x = "Returning Week 1 Starters",
    y = "Sack Rate"
  ) +
  theme_minimal()