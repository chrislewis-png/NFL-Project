# Relationship between sack rate and offensive scoring
cor.test(
  nfl_master$sack_rate,
  nfl_master$points_per_game
)

# Relationship between sack rate and winning percentage
cor.test(
  nfl_master$sack_rate,
  nfl_master$pct
)

# Relationship between sack rate and passing yards
cor.test(
  nfl_master$sack_rate,
  nfl_master$passing_yards_per_game
)


library(ggplot2)
library(scales)

ggplot(nfl_master, aes(x = sack_rate, y = points_per_game)) +
  geom_point(alpha = 0.65) +
  geom_smooth(method = "lm", se = TRUE) +
  scale_x_continuous(labels = percent_format()) +
  labs(
    title = "Pass Protection and Offensive Scoring",
    subtitle = "NFL Teams, 2021–2025",
    x = "Sack Rate",
    y = "Points Per Game"
  ) +
  theme_minimal()


cor.test(
  nfl_master$sack_rate,
  nfl_master$points_per_game
)

cor.test(
  nfl_master$sack_rate,
  nfl_master$pct
)


ggplot(nfl_master, aes(x = sack_rate, y = pct)) +
  geom_point(alpha = 0.65) +
  geom_smooth(method = "lm", se = TRUE) +
  scale_x_continuous(labels = scales::percent_format()) +
  scale_y_continuous(labels = scales::percent_format()) +
  labs(
    title = "Pass Protection and Team Success",
    subtitle = "NFL Teams, 2021–2025",
    x = "Sack Rate",
    y = "Winning Percentage"
  ) +
  theme_minimal()


ggplot(nfl_master, aes(x = sack_rate, y = passing_yards_per_game)) +
  geom_point(alpha = 0.65) +
  geom_smooth(method = "lm", se = TRUE) +
  scale_x_continuous(labels = scales::percent_format()) +
  labs(
    title = "Pass Protection and Passing Production",
    subtitle = "NFL Teams, 2021–2025",
    x = "Sack Rate",
    y = "Passing Yards Per Game"
  ) +
  theme_minimal()

correlation_summary <- data.frame(
  Relationship = c(
    "Passing Yards Per Game",
    "Points Per Game",
    "Winning Percentage"
  ),
  Correlation = c(
    -0.5640806,
    -0.5113732,
    -0.4361743
  )
)

ggplot(correlation_summary,
       aes(x = reorder(Relationship, Correlation),
           y = Correlation)) +
  geom_col(fill = "steelblue", width = 0.65) +
  geom_text(
    aes(label = sprintf("%.3f", Correlation)),
    hjust = 1.2,
    color = "white",
    fontface = "bold"
  ) +
  coord_flip() +
  scale_y_continuous(
    breaks = c(-0.6, -0.4, -0.2, 0),
    limits = c(-0.7, 0)
  ) +
  labs(
    title = "Pass Protection and NFL Performance",
    subtitle = "Pearson Correlations, 2021–2025",
    x = "",
    y = "Correlation with Sack Rate"
  ) +
  theme_minimal()


library(pdftools)
library(tidyverse)

dir.create(
  "data/raw/nfl_official",
  recursive = TRUE,
  showWarnings = FALSE
)

gamebook_urls <- c(
  "2022" = "https://static.clubs.nfl.com/image/upload/packers/mddlzwapda9lq21chzci",
  "2023" = "https://static.clubs.nfl.com/image/upload/packers/mf36x4s1ngnbghmtjs3q",
  "2025" = "https://static.clubs.nfl.com/image/upload/packers/yg93t1h9kgzmqgjmcj5r"
)

for (season in names(gamebook_urls)) {
  
  destination <- paste0(
    "data/raw/nfl_official/packers_",
    season,
    "_week1.pdf"
  )
  
  download.file(
    gamebook_urls[season],
    destination,
    mode = "wb"
  )
}

# Extract the first page of each gamebook
pdf_text(
  "data/raw/nfl_official/packers_2022_week1.pdf"
)[1]

pdf_text(
  "data/raw/nfl_official/packers_2023_week1.pdf"
)[1]

pdf_text(
  "data/raw/nfl_official/packers_2025_week1.pdf"
)[1]


packers_lineups <- tibble(
  season = 2021:2025,
  
  LT = c(
    "E. Jenkins",
    "Y. Nijman",
    "D. Bakhtiari",
    "R. Walker",
    "R. Walker"
  ),
  
  LG = c(
    "L. Patrick",
    "J. Runyan",
    "E. Jenkins",
    "E. Jenkins",
    "A. Banks"
  ),
  
  C = c(
    "J. Myers",
    "J. Myers",
    "J. Myers",
    "J. Myers",
    "E. Jenkins"
  ),
  
  RG = c(
    "R. Newman",
    "J. Hanson",
    "J. Runyan",
    "S. Rhyan",
    "S. Rhyan"
  ),
  
  RT = c(
    "B. Turner",
    "R. Newman",
    "Z. Tom",
    "Z. Tom",
    "Z. Tom"
  )
)

print(packers_lineups)

write_csv(
  packers_lineups,
  "data/processed/packers_lineups_2021_2025.csv"
)


