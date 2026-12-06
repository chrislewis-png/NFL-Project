# -----------------------------------------
# SOURCE 3: OFFICIAL NFL DOCUMENT
# METHOD: PDF TEXT EXTRACTION
# -----------------------------------------

library(tidyverse)
library(rvest)
library(httr)
library(janitor)
library(pdftools)
library(stringr)

# Official NFL Record & Fact Book
pdf_url <- paste0(
  "https://static.clubs.nfl.com/image/upload/",
  "saints/bvaqvsl0fwdhlxu6wnw2.pdf"
)

pdf_path <- "data/raw/nfl_official/nfl_record_fact_book_2025.pdf"

# Download PDF
download.file(
  pdf_url,
  destfile = pdf_path,
  mode = "wb"
)

# Extract text from every PDF page
nfl_pages <- pdf_text(pdf_path)

# Combine pages into a data frame
nfl_text <- tibble(
  page_number = seq_along(nfl_pages),
  page_text = nfl_pages
)

# Find pages mentioning relevant statistics
relevant_pages <- nfl_text %>%
  filter(
    str_detect(
      page_text,
      regex(
        "team statistics|sacked|passing yards|total offense",
        ignore_case = TRUE
      )
    )
  )

# Save all extracted text
write_csv(
  nfl_text,
  "data/raw/nfl_official/nfl_pdf_extracted_text.csv"
)

# Save only relevant pages
write_csv(
  relevant_pages,
  "data/raw/nfl_official/nfl_relevant_pages.csv"
)

# Print pages for inspection
print(relevant_pages, n = Inf)