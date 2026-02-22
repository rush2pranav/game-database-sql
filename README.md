# Game Analytics SQL Database & Query Portfolio

A relational database modeling a multiplayer RPG game environment, with 20 analytical queries demonstrating the SQL skills used by game analytics and data teams. Built on SQL Server.

## Project Overview

This project simulates the backend data layer of a live-service multiplayer game. It includes a fully normalized schema, realistic seed data (200+ players, 2000+ sessions, 800+ transactions, 300+ PvP matches), and 20 production-style analytical queries organized by business domain.

The goal is to demonstrate how SQL is used in the games industry to answer real questions about player behavior, monetization, competitive balance, and community engagement.

## Database Schema

The database contains **11 tables** modeling core game systems:

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│   Players    │────▶│   Sessions   │     │    Items     │
│              │     └──────────────┘     └──────┬───────┘
│  200 rows    │                                 │
└──┬───┬───┬───┘     ┌──────────────┐     ┌──────┴───────┐
   │   │   │    ────▶│ GuildMembers │     │ Transactions │
   │   │   │         └──────┬───────┘     │  800 rows    │
   │   │   │         ┌──────┴───────┐     └──────────────┘
   │   │   └────────▶│    Guilds    │
   │   │             │   15 rows    │
   │   │             └──────────────┘
   │   │
   │   │  ┌──────────────┐     ┌──────────────┐
   │   └─▶│ MatchPlayers │────▶│ MatchResults│
   │      └──────────────┘     │  300 rows    │
   │                           └──────────────┘
   │
   │  ┌──────────────────┐     ┌──────────────┐
   ├─▶│PlayerAchievements│────▶│ Achievements│
   │  └──────────────────┘     │   20 rows    │
   │                           └──────────────┘
   │  ┌──────────────┐
   └─▶│ DailyLogins │
      └──────────────┘
```

### Key Design Decisions
- **Normalized to 3NF** to avoid redundancy while keeping query performance practical
- **Composite primary keys** on junction tables (GuildMembers, MatchPlayers, PlayerAchievements, DailyLogins)
- **Realistic data distributions:** 75% low-level players, 20% mid, 5% high — in order to mirror real game population
- **Multiple currency types** (USD, GEM, GOLD) to model both real-money and in-game economies

## Query Portfolio — 20 Analytical Queries

### Section 1: Player Engagement & Retention
| # | Query | Techniques | Business Purpose |
|---|-------|-----------|-----------------|
| Q1 | Daily Active Users (DAU) | Aggregation, Date filtering | Core KPI for live-service games |
| Q2 | Retention Cohort Analysis (D1/D7/D30) | CTE, LEFT JOIN, Conditional aggregation | Measure new player retention by signup month |
| Q3 | Player Engagement Segmentation | CASE expression, Subquery | Classify players as Active/At-Risk/Lapsed/Churned |
| Q4 | Session Duration by Platform & Mode | GROUP BY, Multi-column aggregation | Understand play patterns across platforms |

### Section 2: Monetization & Economy
| # | Query | Techniques | Business Purpose |
|---|-------|-----------|-----------------|
| Q5 | Monthly Revenue by Currency Type | Date formatting, Aggregation | Track spending trends across currency types |
| Q6 | Top 10 Whales (Highest Spenders) | Subquery, JOIN | Identify VIP players driving revenue |
| Q7 | Item Sales by Rarity Tier | LEFT JOIN, Custom sort with CASE | Analyze which item tiers perform best |
| Q8 | Free-to-Premium Conversion Rate | Conditional aggregation | Measure upgrade funnel effectiveness |

### Section 3: PvP & Competitive Analysis
| # | Query | Techniques | Business Purpose |
|---|-------|-----------|-----------------|
| Q9 | PvP Leaderboard (Win Rate + K/D) | HAVING, Calculated columns | Power leaderboards and ranking systems |
| Q10 | Map Balance Analysis | JOIN, Conditional aggregation | Detect maps with unfair team advantages |
| Q11 | Game Mode Popularity by Time of Day | DATEPART, CASE | Optimize server allocation and matchmaking |
| Q12 | Rolling 5-Match Performance Average | Window function (ROWS BETWEEN) | Track skill progression for matchmaking |

### Section 4: Social & Guild Analytics
| # | Query | Techniques | Business Purpose |
|---|-------|-----------|-----------------|
| Q13 | Guild Leaderboard | Multiple JOINs, Subquery | Drive competitive guild features |
| Q14 | Guild vs Solo Player Comparison | LEFT JOIN, Multiple subqueries | Quantify guild impact on engagement/spending |

### Section 5: Advanced Analytics
| # | Query | Techniques | Business Purpose |
|---|-------|-----------|-----------------|
| Q15 | Player Lifetime Value (LTV) by Cohort | CTE, Cumulative window function | Calculate revenue per cohort over time |
| Q16 | Country-Level KPI Dashboard | LEFT JOIN, ARPU calculation | Regional market strategy comparison |
| Q17 | At-Risk Whale Identification | Multiple subqueries, Date math | Priority re-engagement targeting |
| Q18 | Achievement Completion Funnel | RANK() window function | Tune game progression difficulty |
| Q19 | Platform Migration Analysis | CTE, COUNT DISTINCT | Understand cross-platform behavior |
| Q20 | WAU Trend with Week-over-Week Growth | LAG() window function | Executive-level player base health KPI |

## Tools & Technologies

- **SQL Server Express** — database engine
- **T-SQL** — all queries written in T-SQL dialect
- **VS Code + mssql extension** — development environment

### SQL Techniques Demonstrated
- Common Table Expressions (CTEs)
- Window Functions (ROW_NUMBER, RANK, LAG, SUM OVER, AVG OVER with ROWS BETWEEN)
- Subqueries (correlated and non-correlated)
- Conditional Aggregation (CASE inside SUM/COUNT)
- Multiple JOIN types (INNER, LEFT)
- Date functions (DATEDIFF, DATEADD, DATEPART, DATEFROMPARTS)
- HAVING clause for post-aggregation filtering

## Project Structure

```
game-database-sql/
├── schema/
│   └── 01_create_database.sql    # Database and table creation
├── seed-data/
│   └── 02_seed_data.sql          # Realistic data generation (procedural)
├── queries/
│   └── 03_analytical_queries.sql # 20 analytical queries with documentation
├── README.md
└── LICENSE
```

## Getting Started

### Prerequisites
- SQL Server Express (free) or SQL Server Developer Edition
- VS Code with mssql extension (or any SQL client)

### Setup
```bash
# Clone the repository
git clone https://github.com/rush2pranav/game-database-sql.git

# Open in VS Code and connect to your SQL Server instance
# Then run the scripts in order:
# 1. schema/01_create_database.sql     (creates database + tables)
# 2. seed-data/02_seed_data.sql        (populates with ~5000+ rows)
# 3. queries/03_analytical_queries.sql  (run individual queries)
```

### Running Queries
In VS Code, highlight any individual query and press **Ctrl+Shift+E** to execute just that selection. Each query is self-contained and can be run independently.

## What I Learned

- **Schema design requires business context.** Choosing which entities to model and how to relate them depends entirely on what questions you need to answer. I designed the schema around the queries I knew game teams would need.
- **Realistic data distributions matter.** Using weighted randomness (75% low-level players, few whales, churn patterns) makes the analytical results meaningful rather than just syntactically correct.
- **Window functions are essential for game analytics.** Rolling averages, cumulative LTV, and week-over-week comparisons are impossible or extremely awkward without them.
- **Every query should answer a business question.** Writing SQL in a vacuum is less valuable than showing you understand *why* the query matters to a game team.

## Potential Extensions

- Add stored procedures for common reports (daily KPI snapshot, weekly executive summary)
- Create indexed views for frequently-run dashboard queries
- Add a Player Events table for funnel analysis (tutorial completion, first purchase, first PvP match)
- Implement slowly changing dimensions (SCD Type 2) for tracking player level/status changes over time

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

*Built as part of a Game Data Analytics portfolio. Open to feedback — feel free to open an issue or connect with me on [LinkedIn](https://www.linkedin.com/in/phulpagarpranav/).*