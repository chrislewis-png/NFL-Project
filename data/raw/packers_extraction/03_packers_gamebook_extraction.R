library(tidyverse)
library(pdftools)
library(stringr)



# Download the official gamebook PDF
pdf_url <- gamebook_link[1]

dir.create(
  "data/raw/packers_gamebooks",
  recursive = TRUE,
  showWarnings = FALSE
)


# Load 2024 Week 1 gamebook
page_data_2024 <- pdftools::pdf_data(
  "data/raw/nfl_official/packers_2024_week1_gamebook.pdf"
)[[1]]

# Extract Packers offensive players
packers_offense_2024 <- page_data_2024 %>%
  filter(x >= 55, x < 110, y >= 246, y <= 390)

# Extract offensive line position labels
position_rows_2024 <- page_data_2024 %>%
  filter(
    x < 55,
    y >= 246,
    y <= 390,
    text %in% c("LT", "LG", "C", "RG", "RT")
  ) %>%
  select(y, position = text)

# Extract player names and jersey numbers
player_rows_2024 <- packers_offense_2024 %>%
  filter(y >= 246, y <= 390) %>%
  group_by(y) %>%
  summarise(
    jersey_number = as.integer(text[grepl("^\\d{1,2}$", text)][1]),
    player_name = text[grepl("\\.", text)][1],
    .groups = "drop"
  )

# Match positions with players
packers_ol_2024 <- position_rows_2024 %>%
  left_join(player_rows_2024, by = "y") %>%
  arrange(y)

print(packers_ol_2024)

# Extract PDF word positions
page_data <- pdftools::pdf_data(
  "data/raw/nfl_official/packers_2021_week1.pdf"
)[[1]]

# Identify the Packers' offensive column
packers_offense <- page_data %>%
  filter(x >= 55, x < 110, y >= 246, y <= 390)

# Display the extracted words
print(packers_offense, n = 100)

# Extract offensive line position labels
position_rows <- page_data %>%
  filter(
    x < 55,
    y >= 261,
    y <= 345,
    text %in% c("LT", "LG", "C", "RG", "RT")
  ) %>%
  select(y, position = text)

# Extract player names and jersey numbers
player_rows <- packers_offense %>%
  filter(y >= 261, y <= 345) %>%
  group_by(y) %>%
  summarise(
    jersey_number = as.integer(text[grepl("^\\d{1,2}$", text)][1]),
    player_name = text[grepl("\\.", text)][1],
    .groups = "drop"
  )

# Match positions with players using their row coordinates
packers_ol <- position_rows %>%
  left_join(player_rows, by = "y") %>%
  arrange(y)

print(packers_ol)