USE GameAnalyticsDB;
GO

-- ============================================================
-- GAME ANALYTICS SQL QUERY PORTFOLIO
-- 20 analytical queries organized by business domain
-- Demonstrates: JOINs, CTEs, Window Functions, Subqueries,
--               Aggregation, CASE expressions, Date functions
-- ============================================================


-- ============================================================
-- SECTION 1: PLAYER ENGAGEMENT & RETENTION
-- ============================================================

-- Q1: Daily Active Users (DAU) for the last 30 days
-- Business use: Core KPI tracked by every live-service game team
SELECT 
    login_date,
    COUNT(DISTINCT player_id) AS daily_active_users
FROM DailyLogins
WHERE login_date >= DATEADD(DAY, -30, CAST(GETDATE() AS DATE))
GROUP BY login_date
ORDER BY login_date;


-- Q2: Day 1, Day 7, Day 30 Retention Rates by Signup Cohort (Monthly)
-- Business use: Measures how well the game retains new players over time
-- Technique: CTE + LEFT JOIN + conditional aggregation
WITH Cohorts AS (
    SELECT 
        player_id,
        signup_date,
        DATEFROMPARTS(YEAR(signup_date), MONTH(signup_date), 1) AS cohort_month
    FROM Players
),
RetentionCheck AS (
    SELECT 
        c.player_id,
        c.cohort_month,
        MIN(CASE WHEN DATEDIFF(DAY, c.signup_date, d.login_date) = 1 
            THEN 1 ELSE 0 END) AS returned_day1,
        MAX(CASE WHEN DATEDIFF(DAY, c.signup_date, d.login_date) = 7 
            THEN 1 ELSE 0 END) AS returned_day7,
        MAX(CASE WHEN DATEDIFF(DAY, c.signup_date, d.login_date) = 30 
            THEN 1 ELSE 0 END) AS returned_day30
    FROM Cohorts c
    LEFT JOIN DailyLogins d ON c.player_id = d.player_id
    GROUP BY c.player_id, c.cohort_month, c.signup_date
)
SELECT 
    cohort_month,
    COUNT(*) AS cohort_size,
    CAST(SUM(returned_day1) * 100.0 / COUNT(*) AS DECIMAL(5,1)) AS day1_retention_pct,
    CAST(SUM(returned_day7) * 100.0 / COUNT(*) AS DECIMAL(5,1)) AS day7_retention_pct,
    CAST(SUM(returned_day30) * 100.0 / COUNT(*) AS DECIMAL(5,1)) AS day30_retention_pct
FROM RetentionCheck
GROUP BY cohort_month
HAVING COUNT(*) >= 5
ORDER BY cohort_month;


-- Q3: Player Segmentation by Engagement Level
-- Business use: Classify players for targeted re-engagement campaigns
-- Technique: CASE expression with multiple conditions
SELECT
    CASE
        WHEN DATEDIFF(DAY, last_login, GETDATE()) <= 7  THEN '1. Active (7d)'
        WHEN DATEDIFF(DAY, last_login, GETDATE()) <= 30 THEN '2. At Risk (8-30d)'
        WHEN DATEDIFF(DAY, last_login, GETDATE()) <= 90 THEN '3. Lapsed (31-90d)'
        ELSE '4. Churned (90d+)'
    END AS engagement_segment,
    COUNT(*) AS player_count,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Players) AS DECIMAL(5,1)) AS pct_of_total,
    AVG(player_level) AS avg_level,
    AVG(total_playtime_hours) AS avg_playtime_hours,
    SUM(CAST(is_premium AS INT)) AS premium_count
FROM Players
GROUP BY 
    CASE
        WHEN DATEDIFF(DAY, last_login, GETDATE()) <= 7  THEN '1. Active (7d)'
        WHEN DATEDIFF(DAY, last_login, GETDATE()) <= 30 THEN '2. At Risk (8-30d)'
        WHEN DATEDIFF(DAY, last_login, GETDATE()) <= 90 THEN '3. Lapsed (31-90d)'
        ELSE '4. Churned (90d+)'
    END
ORDER BY engagement_segment;


-- Q4: Average Session Duration by Platform and Game Mode
-- Business use: Understand how play patterns differ across platforms
SELECT
    platform,
    game_mode,
    COUNT(*) AS session_count,
    AVG(duration_minutes) AS avg_duration_min,
    MIN(duration_minutes) AS min_duration_min,
    MAX(duration_minutes) AS max_duration_min
FROM Sessions
GROUP BY platform, game_mode
ORDER BY platform, avg_duration_min DESC;


-- ============================================================
-- SECTION 2: MONETIZATION & ECONOMY
-- ============================================================

-- Q5: Revenue by Currency Type (Monthly Trend)
-- Business use: Track real-money vs in-game currency spending trends
SELECT
    FORMAT(transaction_date, 'yyyy-MM') AS month,
    currency_type,
    COUNT(*) AS transaction_count,
    SUM(amount * quantity) AS total_revenue,
    AVG(amount * quantity) AS avg_transaction_value
FROM Transactions
GROUP BY FORMAT(transaction_date, 'yyyy-MM'), currency_type
ORDER BY month, currency_type;


-- Q6: Top 10 Highest-Spending Players (Whale Analysis)
-- Business use: Identify VIP players who drive disproportionate revenue
-- Technique: Subquery + JOIN
SELECT TOP 10
    p.player_id,
    p.username,
    p.country,
    p.player_level,
    p.is_premium,
    t.total_spent_usd,
    t.total_transactions,
    t.unique_items_bought
FROM Players p
JOIN (
    SELECT 
        player_id,
        SUM(CASE WHEN currency_type = 'USD' THEN amount * quantity ELSE 0 END) AS total_spent_usd,
        COUNT(*) AS total_transactions,
        COUNT(DISTINCT item_id) AS unique_items_bought
    FROM Transactions
    GROUP BY player_id
) t ON p.player_id = t.player_id
ORDER BY t.total_spent_usd DESC;


-- Q7: Item Sales Performance by Rarity Tier
-- Business use: Understand which item tiers generate the most activity and revenue
SELECT
    i.rarity,
    i.item_type,
    COUNT(t.transaction_id) AS times_purchased,
    SUM(t.amount * t.quantity) AS total_revenue,
    COUNT(DISTINCT t.player_id) AS unique_buyers,
    CAST(AVG(t.amount) AS DECIMAL(10,2)) AS avg_price_paid
FROM Items i
LEFT JOIN Transactions t ON i.item_id = t.item_id
GROUP BY i.rarity, i.item_type
ORDER BY 
    CASE i.rarity 
        WHEN 'Common' THEN 1 WHEN 'Uncommon' THEN 2 
        WHEN 'Rare' THEN 3 WHEN 'Epic' THEN 4 
        WHEN 'Legendary' THEN 5 
    END,
    i.item_type;


-- Q8: Conversion Rate — Free to Premium
-- Business use: Measure the percentage of players who upgrade to premium
-- Technique: Conditional aggregation
SELECT
    DATEFROMPARTS(YEAR(signup_date), MONTH(signup_date), 1) AS signup_month,
    COUNT(*) AS total_signups,
    SUM(CAST(is_premium AS INT)) AS premium_conversions,
    CAST(SUM(CAST(is_premium AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,1)) AS conversion_rate_pct
FROM Players
GROUP BY DATEFROMPARTS(YEAR(signup_date), MONTH(signup_date), 1)
ORDER BY signup_month;


-- ============================================================
-- SECTION 3: PVP & COMPETITIVE ANALYSIS
-- ============================================================

-- Q9: Player PvP Leaderboard — Ranked by Win Rate (min 10 matches)
-- Business use: Power leaderboards and competitive matchmaking data
-- Technique: HAVING filter + calculated columns
SELECT
    p.username,
    p.player_level,
    COUNT(*) AS matches_played,
    SUM(CASE WHEN mp.result = 'Win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN mp.result = 'Loss' THEN 1 ELSE 0 END) AS losses,
    CAST(SUM(CASE WHEN mp.result = 'Win' THEN 1 ELSE 0 END) * 100.0 
         / COUNT(*) AS DECIMAL(5,1)) AS win_rate_pct,
    SUM(mp.kills) AS total_kills,
    SUM(mp.deaths) AS total_deaths,
    CAST(CASE WHEN SUM(mp.deaths) = 0 THEN SUM(mp.kills)
         ELSE SUM(mp.kills) * 1.0 / SUM(mp.deaths) 
    END AS DECIMAL(5,2)) AS kd_ratio
FROM MatchPlayers mp
JOIN Players p ON mp.player_id = p.player_id
GROUP BY p.player_id, p.username, p.player_level
HAVING COUNT(*) >= 10
ORDER BY win_rate_pct DESC, kd_ratio DESC;


-- Q10: Map Balance Analysis — Win Rate by Team per Map
-- Business use: Identify maps where one team has an unfair advantage
SELECT
    mr.map_name,
    mp.team,
    COUNT(*) AS rounds_played,
    SUM(CASE WHEN mp.result = 'Win' THEN 1 ELSE 0 END) AS wins,
    CAST(SUM(CASE WHEN mp.result = 'Win' THEN 1 ELSE 0 END) * 100.0 
         / COUNT(*) AS DECIMAL(5,1)) AS win_rate_pct
FROM MatchPlayers mp
JOIN MatchResults mr ON mp.match_id = mr.match_id
WHERE mp.team IS NOT NULL
GROUP BY mr.map_name, mp.team
ORDER BY mr.map_name, mp.team;


-- Q11: Most Popular Game Modes by Time of Day
-- Business use: Optimize server allocation and matchmaking queues
SELECT
    CASE 
        WHEN DATEPART(HOUR, mr.match_date) BETWEEN 6 AND 11 THEN 'Morning (6-11)'
        WHEN DATEPART(HOUR, mr.match_date) BETWEEN 12 AND 17 THEN 'Afternoon (12-17)'
        WHEN DATEPART(HOUR, mr.match_date) BETWEEN 18 AND 23 THEN 'Evening (18-23)'
        ELSE 'Night (0-5)'
    END AS time_of_day,
    mr.game_mode,
    COUNT(*) AS match_count,
    AVG(mr.duration_minutes) AS avg_match_duration
FROM MatchResults mr
GROUP BY
    CASE 
        WHEN DATEPART(HOUR, mr.match_date) BETWEEN 6 AND 11 THEN 'Morning (6-11)'
        WHEN DATEPART(HOUR, mr.match_date) BETWEEN 12 AND 17 THEN 'Afternoon (12-17)'
        WHEN DATEPART(HOUR, mr.match_date) BETWEEN 18 AND 23 THEN 'Evening (18-23)'
        ELSE 'Night (0-5)'
    END,
    mr.game_mode
ORDER BY time_of_day, match_count DESC;


-- Q12: Player Performance Trend — Rolling 5-Match Average
-- Business use: Track skill progression for matchmaking rating systems
-- Technique: Window function with ROWS BETWEEN
WITH PlayerMatches AS (
    SELECT
        mp.player_id,
        p.username,
        mr.match_date,
        mp.kills,
        mp.deaths,
        mp.score,
        ROW_NUMBER() OVER (PARTITION BY mp.player_id ORDER BY mr.match_date) AS match_num
    FROM MatchPlayers mp
    JOIN Players p ON mp.player_id = p.player_id
    JOIN MatchResults mr ON mp.match_id = mr.match_id
)
SELECT
    player_id,
    username,
    match_date,
    score,
    AVG(score) OVER (
        PARTITION BY player_id 
        ORDER BY match_num 
        ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
    ) AS rolling_5_avg_score,
    match_num
FROM PlayerMatches
WHERE player_id IN (
    SELECT TOP 5 player_id 
    FROM MatchPlayers 
    GROUP BY player_id 
    HAVING COUNT(*) >= 15 
    ORDER BY COUNT(*) DESC
)
ORDER BY player_id, match_num;


-- ============================================================
-- SECTION 4: SOCIAL & GUILD ANALYTICS
-- ============================================================

-- Q13: Guild Leaderboard — Ranked by Combined Member Performance
-- Business use: Drive competitive guild features and rewards
-- Technique: Multiple JOINs + aggregation
SELECT
    g.guild_name,
    g.guild_level,
    g.member_count,
    AVG(p.player_level) AS avg_member_level,
    SUM(p.total_playtime_hours) AS total_guild_playtime,
    COALESCE(pvp.total_guild_kills, 0) AS total_guild_kills,
    COALESCE(pvp.total_guild_wins, 0) AS total_guild_wins
FROM Guilds g
JOIN GuildMembers gm ON g.guild_id = gm.guild_id
JOIN Players p ON gm.player_id = p.player_id
LEFT JOIN (
    SELECT 
        gm2.guild_id,
        SUM(mp.kills) AS total_guild_kills,
        SUM(CASE WHEN mp.result = 'Win' THEN 1 ELSE 0 END) AS total_guild_wins
    FROM GuildMembers gm2
    JOIN MatchPlayers mp ON gm2.player_id = mp.player_id
    GROUP BY gm2.guild_id
) pvp ON g.guild_id = pvp.guild_id
GROUP BY g.guild_id, g.guild_name, g.guild_level, g.member_count,
         pvp.total_guild_kills, pvp.total_guild_wins
ORDER BY total_guild_kills DESC;


-- Q14: Guild vs Solo Player Comparison
-- Business use: Quantify the impact of guilds on engagement and spending
SELECT
    CASE WHEN gm.player_id IS NOT NULL THEN 'Guild Member' ELSE 'Solo Player' END AS player_type,
    COUNT(DISTINCT p.player_id) AS player_count,
    AVG(p.player_level) AS avg_level,
    AVG(p.total_playtime_hours) AS avg_playtime,
    CAST(SUM(CAST(p.is_premium AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,1)) AS premium_pct,
    AVG(sess.session_count) AS avg_sessions,
    AVG(COALESCE(txn.total_spent, 0)) AS avg_total_spent
FROM Players p
LEFT JOIN GuildMembers gm ON p.player_id = gm.player_id
LEFT JOIN (
    SELECT player_id, COUNT(*) AS session_count
    FROM Sessions GROUP BY player_id
) sess ON p.player_id = sess.player_id
LEFT JOIN (
    SELECT player_id, SUM(amount * quantity) AS total_spent
    FROM Transactions WHERE currency_type = 'USD'
    GROUP BY player_id
) txn ON p.player_id = txn.player_id
GROUP BY CASE WHEN gm.player_id IS NOT NULL THEN 'Guild Member' ELSE 'Solo Player' END;


-- ============================================================
-- SECTION 5: ADVANCED ANALYTICS
-- ============================================================

-- Q15: Player Lifetime Value (LTV) by Signup Cohort
-- Business use: Calculate how much revenue each cohort generates over time
-- Technique: CTE + window function for cumulative sum
WITH CohortSpending AS (
    SELECT
        DATEFROMPARTS(YEAR(p.signup_date), MONTH(p.signup_date), 1) AS cohort_month,
        DATEDIFF(MONTH, p.signup_date, t.transaction_date) AS months_since_signup,
        SUM(CASE WHEN t.currency_type = 'USD' THEN t.amount * t.quantity ELSE 0 END) AS revenue
    FROM Players p
    JOIN Transactions t ON p.player_id = t.player_id
    WHERE t.currency_type = 'USD'
    GROUP BY 
        DATEFROMPARTS(YEAR(p.signup_date), MONTH(p.signup_date), 1),
        DATEDIFF(MONTH, p.signup_date, t.transaction_date)
)
SELECT
    cohort_month,
    months_since_signup,
    revenue,
    SUM(revenue) OVER (
        PARTITION BY cohort_month 
        ORDER BY months_since_signup
    ) AS cumulative_ltv
FROM CohortSpending
WHERE months_since_signup >= 0
ORDER BY cohort_month, months_since_signup;


-- Q16: Country-Level KPI Dashboard
-- Business use: Compare key metrics across regions for market strategy
SELECT
    p.country,
    COUNT(DISTINCT p.player_id) AS total_players,
    AVG(p.player_level) AS avg_level,
    AVG(p.total_playtime_hours) AS avg_playtime,
    CAST(SUM(CAST(p.is_premium AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,1)) AS premium_rate_pct,
    COALESCE(SUM(t.usd_spent), 0) AS total_usd_revenue,
    COALESCE(CAST(SUM(t.usd_spent) / NULLIF(COUNT(DISTINCT p.player_id), 0) 
        AS DECIMAL(10,2)), 0) AS arpu
FROM Players p
LEFT JOIN (
    SELECT player_id, SUM(amount * quantity) AS usd_spent
    FROM Transactions WHERE currency_type = 'USD'
    GROUP BY player_id
) t ON p.player_id = t.player_id
GROUP BY p.country
ORDER BY total_usd_revenue DESC;


-- Q17: Identify At-Risk Whales (High spenders showing churn signals)
-- Business use: Priority list for customer success / re-engagement team
-- Technique: Subquery + multiple conditions
SELECT
    p.username,
    p.country,
    p.player_level,
    p.last_login,
    DATEDIFF(DAY, p.last_login, GETDATE()) AS days_since_login,
    t.total_usd_spent,
    t.last_purchase_date,
    s.avg_session_duration,
    s.last_session_date
FROM Players p
JOIN (
    SELECT 
        player_id, 
        SUM(CASE WHEN currency_type = 'USD' THEN amount * quantity ELSE 0 END) AS total_usd_spent,
        MAX(transaction_date) AS last_purchase_date
    FROM Transactions
    GROUP BY player_id
    HAVING SUM(CASE WHEN currency_type = 'USD' THEN amount * quantity ELSE 0 END) > 0
) t ON p.player_id = t.player_id
LEFT JOIN (
    SELECT 
        player_id,
        AVG(duration_minutes) AS avg_session_duration,
        MAX(login_time) AS last_session_date
    FROM Sessions
    GROUP BY player_id
) s ON p.player_id = s.player_id
WHERE DATEDIFF(DAY, p.last_login, GETDATE()) > 14  -- Haven't logged in for 2+ weeks
ORDER BY t.total_usd_spent DESC;


-- Q18: Achievement Completion Funnel
-- Business use: Identify achievements that are too easy/hard, tune game progression
-- Technique: Window function for ranking
SELECT
    a.achievement_name,
    a.category,
    a.points,
    COUNT(pa.player_id) AS times_earned,
    CAST(COUNT(pa.player_id) * 100.0 / (SELECT COUNT(*) FROM Players) 
        AS DECIMAL(5,1)) AS completion_rate_pct,
    RANK() OVER (ORDER BY COUNT(pa.player_id) DESC) AS popularity_rank
FROM Achievements a
LEFT JOIN PlayerAchievements pa ON a.achievement_id = pa.achievement_id
GROUP BY a.achievement_id, a.achievement_name, a.category, a.points
ORDER BY completion_rate_pct DESC;


-- Q19: Platform Migration Analysis — Do Players Switch Platforms?
-- Business use: Understand cross-platform behavior for feature prioritization
-- Technique: CTE + COUNT DISTINCT + CASE
WITH PlayerPlatforms AS (
    SELECT
        player_id,
        COUNT(DISTINCT platform) AS platforms_used,
        COUNT(*) AS total_sessions
    FROM Sessions
    GROUP BY player_id
)
SELECT
    CASE 
        WHEN platforms_used = 1 THEN 'Single Platform'
        WHEN platforms_used = 2 THEN 'Dual Platform'
        ELSE 'Multi Platform (3+)'
    END AS platform_behavior,
    COUNT(*) AS player_count,
    AVG(total_sessions) AS avg_sessions,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM PlayerPlatforms) AS DECIMAL(5,1)) AS pct_of_players
FROM PlayerPlatforms
GROUP BY 
    CASE 
        WHEN platforms_used = 1 THEN 'Single Platform'
        WHEN platforms_used = 2 THEN 'Dual Platform'
        ELSE 'Multi Platform (3+)'
    END
ORDER BY platform_behavior;


-- Q20: Weekly Active Users Trend with Week-over-Week Growth
-- Business use: Executive-level KPI showing player base health
-- Technique: Window function LAG for period comparison
WITH WeeklyDAU AS (
    SELECT
        DATEPART(YEAR, login_date) AS yr,
        DATEPART(WEEK, login_date) AS wk,
        MIN(login_date) AS week_start,
        COUNT(DISTINCT player_id) AS weekly_active_users
    FROM DailyLogins
    GROUP BY DATEPART(YEAR, login_date), DATEPART(WEEK, login_date)
)
SELECT
    week_start,
    weekly_active_users AS wau,
    LAG(weekly_active_users) OVER (ORDER BY yr, wk) AS prev_week_wau,
    CAST(
        (weekly_active_users - LAG(weekly_active_users) OVER (ORDER BY yr, wk)) * 100.0
        / NULLIF(LAG(weekly_active_users) OVER (ORDER BY yr, wk), 0)
    AS DECIMAL(5,1)) AS wow_growth_pct
FROM WeeklyDAU
ORDER BY yr, wk;