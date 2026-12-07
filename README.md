# Offensive lines in the nfl and their effect on team performance

ISA 401 Final Project, Fall 2026, Chris Lewis, Section A


## Submission

| Item | Link |
|---|---|
| Dashboard (Tableau Public or Power BI) | [https://public.tableau.com:9443/views/NFLOffensiveLineDashboard/Story1?:language=en-US&:sid=&:redirect=auth&publish=yes&showOnboarding=true&:display_count=n&:origin=viz_share_link] |
| Recorded technical presentation (YouTube, unlisted) | [https://youtu.be/Hpgo-sbJkCI] |
| This repository | https://github.com/chrislewis-png/NFL-Project |

## Team

| Member | What I built | Portfolio project entry |
|---|---|---|
| Chris Lewis | Acquisition, Cleaning, Merge, and Validation. Along with technical presentation and dashboard | [https://chrislewis-png.github.io/portfolio/] |


Each member adds this project to their own portfolio site, in their own words, with a link
back to this repository and the dashboard, and updates the Skills section of their portfolio
and of their `business_intelligence` README with skills they used in this project.

## The Question

To what extent does offensive line performance influence NFL team success?

Offensive line performance is often overlooked when evaluating why NFL teams succeed or struggle. By collecting and combining team statistics from multiple sources rather than relying on one prepackaged dataset, we can examine these relationships across five seasons and investigate how personnel changes may contribute to the results. This approach also allows us to compare league-wide trends with a more detailed team-level case study.

## Data Sources

At least three real-world sources, collected with at least two methods (web scraping, API,
LLM extraction from text).

| Source | Link | Method | One row is | Code |
|---|---|---|---|---|
| NFL.com Standings | [https://www.nfl.com/standings/] | web scraping | One team for a given season | `markdowns/01_acquire.Rmd` |
| Football Database | [https://www.footballdb.com/] | Web scraping | One NFL team's passing statistics for one season | `markdowns/01_acquire.Rmd` |
| ESPN NFL API | [https://site.api.espn.com/apis/site/v2/sports/football/nfl/] | API extraction (JSON) | One Green Bay Packers regular-season game |  `markdowns/01_acquire.Rmd` |
| [fficial NFL/Packers Gamebooks | [https://www.packers.com/] | LLM extraction | One game's official starting lineup and player information | `markdowns/01_acquire.Rmd` |

## Pipeline

| Step | File | What it does |
|---|---|---|
| 1. Acquire | `markdowns/01_acquire.Rmd` | This step downloads and saves the raw data I used. |
| 2. Clean and transform | `markdowns/02_clean.Rmd` | This step cleans the raw data and standardizes variables. |
| 3. Merge | `markdowns/03_merge.Rmd` | This step merges my data in a master dataset to be used later. |
| 4. Validate and summarize | `markdowns/04_validate.Rmd` | This step makes sure my data is trustworthy and useful. |

Raw files go in `data/raw/`; the cleaned and merged files go in `data/processed/`.

## How to Reproduce

1. R version: [4.x.x]. Packages: [list them, or point to the setup chunk that installs them].
2. API keys: None needed
3. Knit the four files in `markdowns/` in order, 01 to 04. Also run the code in each source folder.

## The Final Dataset

- File: `data/processed/nfl_master_2021_2025.csv`
- One row is: One NFL team's regular-season performance during one season.
- Rows and columns: 160 rows and 22 columns

| Column | Type | Description | Source |
|---|---|---|---|
| `team` | Character | NFL team name | NFL.com / Football Database |
| `season` | Integer | NFL season year | NFL.com / Football Database |
| `w` | Numeric | Regular-season wins | NFL.com |
| `l` | Numeric | Regular-season losses | NFL.com |
| `t` | Numeric | Regular-season ties | NFL.com |
| `pct` | Numeric | Team winning percentage | NFL.com |
| `pf` | Numeric | Total points scored | NFL.com |
| `pa` | Numeric | Total points allowed | NFL.com |
| `gms` | Numeric | Games played | Football Database |
| `att` | Numeric | Passing attempts | Football Database |
| `cmp` | Numeric | Completed passes | Football Database |
| `yds` | Numeric | Total passing yards | Football Database |
| `td` | Numeric | Passing touchdowns | Football Database |
| `int` | Numeric | Interceptions thrown | Football Database |
| `sack` | Numeric | Sacks allowed | Football Database |
| `loss` | Numeric | Yards lost due to sacks | Football Database |
| `net_yds` | Numeric | Net passing yards | Football Database |
| `yds_g` | Numeric | Passing yards per game | Football Database |
| `sack_rate` | Numeric | Sacks divided by passing attempts plus sacks | Calculated |
| `sacks_per_game` | Numeric | Sacks allowed per game | Calculated |
| `passing_yards_per_game` | Numeric | Passing yards divided by games played | Calculated |
| `points_per_game` | Numeric | Points scored divided by games played | Calculated |

## Data Issues and How We Handled Them

Inconsistent team names: Some sources included duplicated or concatenated team names, such as "Green Bay PackersGreen Bay" and "Detroit LionsLions." Team names were standardized across sources to ensure consistent matching.

Washington team naming: Historical records used different names for the Washington franchise. These were standardized to "Washington Commanders" so records could be matched across seasons and sources.

Mismatched merge keys: Differences in team names initially prevented some records from matching between the standings and passing statistics datasets. Team names were corrected, and the datasets were rechecked using team and season identifiers.

Different season lengths: The NFL changed from a 16-game regular season to a 17-game regular season during the study period. Per-game metrics were calculated to make comparisons across seasons more consistent.

Duplicate records: Duplicate team-season combinations were checked and removed where necessary to maintain one observation per team per season.


## Validation Table

The observations that break an expected rule (impossible values, duplicates, invalid labels or
codes, failed joins). Produced in `markdowns/04_validate.Rmd`.

| Rule | Rows that break it | What we did |
|---|---|---|
| `One record per team per season` | 0 | Confirmed unique team-season combinations |
| `All 32 NFL teams represented` | 0 | Confirmed complete team coverage |
| `All five seasons (2021–2025) represented` | 0 | Confirmed season coverage |
| `Missing sacks, passing attempts, points, or wins` | 0 | Confirmed no missing values in key variables |
| `Invalid sack rates or winning percentages` | 0 | Checked that values fall between 0 and 1 |
| `Unmatched team-season records between standings and passing statistics` |  0 | Standardized team names and rechecked merge keys |

## Limitations

Sack rate as a measure of pass protection: Sacks allowed are used as a proxy for offensive line performance. However, sacks are also influenced by quarterback decisions, offensive schemes, receiver routes, injuries, and opposing defenses.

Team-level analysis: The primary dataset measures team performance rather than individual offensive linemen. It cannot establish how much a particular player contributes to overall team success.

Limited case study: The Green Bay Packers provide a more detailed example of lineup changes and team performance, but findings from one team should not automatically be generalized to the entire NFL.
