-- ============================================================
-- Game Analytics Database Schema
-- A simulated multiplayer RPG game environment
-- ============================================================

-- Create the database
CREATE DATABASE GameAnalyticsDB;
GO

USE GameAnalyticsDB;
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES ORDER BY TABLE_NAME;

-- ============================================================
-- PLAYERS: Core player account information
-- ============================================================
CREATE TABLE Players (
    player_id       INT PRIMARY KEY IDENTITY(1,1),
    username        NVARCHAR(50) NOT NULL UNIQUE,
    email           NVARCHAR(100) NOT NULL,
    country         NVARCHAR(50) NOT NULL,
    signup_date     DATE NOT NULL,
    last_login      DATETIME2,
    player_level    INT DEFAULT 1,
    is_premium      BIT DEFAULT 0,          -- 0 = free, 1 = premium subscriber
    total_playtime_hours DECIMAL(10,2) DEFAULT 0
);

-- ============================================================
-- GUILDS: Player-created organizations
-- ============================================================
CREATE TABLE Guilds (
    guild_id        INT PRIMARY KEY IDENTITY(1,1),
    guild_name      NVARCHAR(100) NOT NULL UNIQUE,
    created_date    DATE NOT NULL,
    leader_id       INT NOT NULL,
    member_count    INT DEFAULT 1,
    guild_level     INT DEFAULT 1,
    FOREIGN KEY (leader_id) REFERENCES Players(player_id)
);

-- ============================================================
-- GUILD_MEMBERS: Many-to-many relationship
-- ============================================================
CREATE TABLE GuildMembers (
    guild_id        INT NOT NULL,
    player_id       INT NOT NULL,
    joined_date     DATE NOT NULL,
    role            NVARCHAR(20) DEFAULT 'Member',  -- Leader, Officer, Member
    PRIMARY KEY (guild_id, player_id),
    FOREIGN KEY (guild_id) REFERENCES Guilds(guild_id),
    FOREIGN KEY (player_id) REFERENCES Players(player_id)
);

-- ============================================================
-- SESSIONS: Individual play sessions
-- ============================================================
CREATE TABLE Sessions (
    session_id      INT PRIMARY KEY IDENTITY(1,1),
    player_id       INT NOT NULL,
    login_time      DATETIME2 NOT NULL,
    logout_time     DATETIME2,
    duration_minutes INT,
    platform        NVARCHAR(20) NOT NULL,  -- PC, PlayStation, Xbox, Mobile
    game_mode       NVARCHAR(30) NOT NULL,  -- PvE, PvP, Raid, Exploration
    FOREIGN KEY (player_id) REFERENCES Players(player_id)
);

-- ============================================================
-- ITEMS: Game items catalog
-- ============================================================
CREATE TABLE Items (
    item_id         INT PRIMARY KEY IDENTITY(1,1),
    item_name       NVARCHAR(100) NOT NULL,
    item_type       NVARCHAR(30) NOT NULL,  -- Weapon, Armor, Consumable, Cosmetic
    rarity          NVARCHAR(20) NOT NULL,  -- Common, Uncommon, Rare, Epic, Legendary
    base_price      DECIMAL(10,2) NOT NULL,
    level_required  INT DEFAULT 1
);

-- ============================================================
-- TRANSACTIONS: In-game purchases (real money & in-game currency)
-- ============================================================
CREATE TABLE Transactions (
    transaction_id  INT PRIMARY KEY IDENTITY(1,1),
    player_id       INT NOT NULL,
    item_id         INT NOT NULL,
    transaction_date DATETIME2 NOT NULL,
    currency_type   NVARCHAR(10) NOT NULL,  -- USD, GEM (premium), GOLD (in-game)
    amount          DECIMAL(10,2) NOT NULL,
    quantity        INT DEFAULT 1,
    FOREIGN KEY (player_id) REFERENCES Players(player_id),
    FOREIGN KEY (item_id) REFERENCES Items(item_id)
);

-- ============================================================
-- MATCH_RESULTS: PvP match outcomes
-- ============================================================
CREATE TABLE MatchResults (
    match_id        INT PRIMARY KEY IDENTITY(1,1),
    match_date      DATETIME2 NOT NULL,
    game_mode       NVARCHAR(30) NOT NULL,  -- Arena, BattleRoyale, TeamDeathmatch
    duration_minutes INT,
    map_name        NVARCHAR(50) NOT NULL
);

-- ============================================================
-- MATCH_PLAYERS: Players in each match + their performance
-- ============================================================
CREATE TABLE MatchPlayers (
    match_id        INT NOT NULL,
    player_id       INT NOT NULL,
    team            NVARCHAR(10),           -- Alpha, Bravo (or NULL for FFA)
    kills           INT DEFAULT 0,
    deaths          INT DEFAULT 0,
    assists         INT DEFAULT 0,
    damage_dealt    INT DEFAULT 0,
    score           INT DEFAULT 0,
    result          NVARCHAR(10) NOT NULL,  -- Win, Loss, Draw
    PRIMARY KEY (match_id, player_id),
    FOREIGN KEY (match_id) REFERENCES MatchResults(match_id),
    FOREIGN KEY (player_id) REFERENCES Players(player_id)
);

-- ============================================================
-- ACHIEVEMENTS: Achievement catalog
-- ============================================================
CREATE TABLE Achievements (
    achievement_id  INT PRIMARY KEY IDENTITY(1,1),
    achievement_name NVARCHAR(100) NOT NULL,
    description     NVARCHAR(255),
    category        NVARCHAR(30) NOT NULL,  -- Combat, Exploration, Social, Economy
    points          INT DEFAULT 10
);

-- ============================================================
-- PLAYER_ACHIEVEMENTS: Tracks which players earned which achievements
-- ============================================================
CREATE TABLE PlayerAchievements (
    player_id       INT NOT NULL,
    achievement_id  INT NOT NULL,
    earned_date     DATETIME2 NOT NULL,
    PRIMARY KEY (player_id, achievement_id),
    FOREIGN KEY (player_id) REFERENCES Players(player_id),
    FOREIGN KEY (achievement_id) REFERENCES Achievements(achievement_id)
);

-- ============================================================
-- DAILY_LOGINS: Tracks daily login streaks for retention analysis
-- ============================================================
CREATE TABLE DailyLogins (
    player_id       INT NOT NULL,
    login_date      DATE NOT NULL,
    PRIMARY KEY (player_id, login_date),
    FOREIGN KEY (player_id) REFERENCES Players(player_id)
);

PRINT 'Schema created successfully!';