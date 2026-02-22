USE GameAnalyticsDB;
GO

-- ============================================================
-- ITEMS (40 items across types and rarities)
-- ============================================================
INSERT INTO Items (item_name, item_type, rarity, base_price, level_required) VALUES
('Iron Sword',        'Weapon',     'Common',    50,    1),
('Steel Blade',       'Weapon',     'Uncommon',  150,   5),
('Shadow Dagger',     'Weapon',     'Rare',      500,   15),
('Dragonfire Staff',  'Weapon',     'Epic',      2000,  30),
('Excalibur',         'Weapon',     'Legendary', 10000, 50),
('Leather Vest',      'Armor',      'Common',    40,    1),
('Chainmail',         'Armor',      'Uncommon',  200,   8),
('Mithril Plate',     'Armor',      'Rare',      800,   20),
('Phoenix Guard',     'Armor',      'Epic',      3000,  35),
('Titan Armor',       'Armor',      'Legendary', 12000, 50),
('Health Potion',     'Consumable', 'Common',    10,    1),
('Mana Elixir',       'Consumable', 'Common',    15,    1),
('Resurrection Scroll','Consumable','Uncommon',  100,   10),
('XP Boost (1hr)',    'Consumable', 'Rare',      300,   1),
('Loot Multiplier',   'Consumable', 'Epic',      800,   1),
('Red Cape',          'Cosmetic',   'Common',    25,    1),
('Golden Wings',      'Cosmetic',   'Rare',      600,   1),
('Shadow Aura',       'Cosmetic',   'Epic',      1500,  1),
('Diamond Crown',     'Cosmetic',   'Legendary', 5000,  1),
('Void Walker Skin',  'Cosmetic',   'Legendary', 8000,  1),
('Bronze Shield',     'Armor',      'Common',    60,    3),
('Elven Bow',         'Weapon',     'Rare',      550,   18),
('Frost Wand',        'Weapon',     'Epic',      2200,  32),
('Thunder Hammer',    'Weapon',     'Legendary', 11000, 48),
('Silk Robes',        'Armor',      'Uncommon',  180,   7),
('Dragon Scale Mail', 'Armor',      'Legendary', 15000, 50),
('Stamina Tonic',     'Consumable', 'Common',    12,    1),
('Shield Scroll',     'Consumable', 'Uncommon',  90,    5),
('Teleport Stone',    'Consumable', 'Rare',      350,   10),
('Guild Banner',      'Cosmetic',   'Uncommon',  200,   1),
('Flame Horse Mount', 'Cosmetic',   'Epic',      2500,  1),
('Spectral Wings',    'Cosmetic',   'Legendary', 7000,  1),
('Wooden Staff',      'Weapon',     'Common',    45,    1),
('Battle Axe',        'Weapon',     'Uncommon',  160,   6),
('Assassin Blade',    'Weapon',     'Rare',      520,   16),
('Holy Avenger',      'Weapon',     'Epic',      2500,  33),
('Padded Armor',      'Armor',      'Common',    35,    1),
('Scale Mail',        'Armor',      'Uncommon',  210,   9),
('Crystal Armor',     'Armor',      'Rare',      900,   22),
('Speed Potion',      'Consumable', 'Common',    10,    1);

-- ============================================================
-- ACHIEVEMENTS (20 achievements)
-- ============================================================
INSERT INTO Achievements (achievement_name, description, category, points) VALUES
('First Blood',       'Win your first PvP match',                 'Combat',      10),
('Centurion',         'Win 100 PvP matches',                      'Combat',      50),
('Untouchable',       'Win a match without dying',                'Combat',      25),
('Kill Streak',       'Get 10 kills in a single match',           'Combat',      30),
('World Explorer',    'Visit all map regions',                    'Exploration', 40),
('Peak Climber',      'Reach the highest point in the world',     'Exploration', 15),
('Deep Diver',        'Explore every underwater cave',            'Exploration', 20),
('Cartographer',      'Uncover 100% of the world map',            'Exploration', 50),
('Guild Founder',     'Create a guild',                           'Social',      15),
('Party Animal',      'Complete 50 group dungeons',               'Social',      30),
('Helping Hand',      'Assist 100 other players',                 'Social',      25),
('Social Butterfly',  'Add 50 friends',                           'Social',      20),
('Big Spender',       'Spend 100,000 gold',                       'Economy',     25),
('Treasure Hunter',   'Open 500 loot chests',                     'Economy',     30),
('Merchant Prince',   'Sell 1,000 items on the auction house',    'Economy',     40),
('First Purchase',    'Make your first premium purchase',         'Economy',     10),
('Dragon Slayer',     'Defeat the Ancient Dragon raid boss',      'Combat',      50),
('Speed Runner',      'Complete the main quest in under 20 hours','Exploration', 35),
('Legendary Collector','Collect 10 legendary items',              'Economy',     50),
('Veteran',           'Play for over 1,000 hours',                'Social',      50);

-- ============================================================
-- PLAYERS (200 players with realistic distribution)
-- ============================================================
-- We'll use a procedural approach to generate varied data

DECLARE @i INT = 1;
DECLARE @countries TABLE (country NVARCHAR(50));
INSERT INTO @countries VALUES 
('United States'),('United Kingdom'),('Canada'),('Germany'),('France'),
('Brazil'),('Japan'),('South Korea'),('Australia'),('Mexico'),
('India'),('Sweden'),('Poland'),('Netherlands'),('Spain');

DECLARE @country NVARCHAR(50);
DECLARE @signupDate DATE;
DECLARE @lastLogin DATETIME2;
DECLARE @level INT;
DECLARE @isPremium BIT;
DECLARE @playtime DECIMAL(10,2);

WHILE @i <= 200
BEGIN
    -- Pick a weighted random country (US more common)
    SELECT TOP 1 @country = country FROM @countries ORDER BY NEWID();
    
    -- Signup dates spread across 2 years (2024-2025)
    SET @signupDate = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 730, '2024-01-01');
    
    -- Last login: most players recent, some churned
    SET @lastLogin = CASE 
        WHEN @i % 5 = 0 THEN DATEADD(DAY, -1 * (ABS(CHECKSUM(NEWID())) % 180 + 30), GETDATE()) -- churned
        ELSE DATEADD(DAY, -1 * (ABS(CHECKSUM(NEWID())) % 14), GETDATE()) -- active
    END;
    
    -- Level: most players low level, few high level (realistic distribution)
    SET @level = CASE
        WHEN @i % 20 = 0 THEN 40 + ABS(CHECKSUM(NEWID())) % 11  -- 5% high level (40-50)
        WHEN @i % 5 = 0  THEN 20 + ABS(CHECKSUM(NEWID())) % 20  -- 20% mid level (20-39)
        ELSE 1 + ABS(CHECKSUM(NEWID())) % 19                      -- 75% low level (1-19)
    END;
    
    -- Premium: ~15% of players
    SET @isPremium = CASE WHEN ABS(CHECKSUM(NEWID())) % 100 < 15 THEN 1 ELSE 0 END;
    
    -- Playtime correlates loosely with level
    SET @playtime = @level * (5 + ABS(CHECKSUM(NEWID())) % 20) + ABS(CHECKSUM(NEWID())) % 50;
    
    INSERT INTO Players (username, email, country, signup_date, last_login, player_level, is_premium, total_playtime_hours)
    VALUES (
        CONCAT('Player_', FORMAT(@i, '000')),
        CONCAT('player', @i, '@email.com'),
        @country,
        @signupDate,
        @lastLogin,
        @level,
        @isPremium,
        @playtime
    );
    
    SET @i = @i + 1;
END;

PRINT 'Players seeded: 200 rows';

-- ============================================================
-- GUILDS (15 guilds)
-- ============================================================
DECLARE @g INT = 1;
DECLARE @leaderIds TABLE (id INT);
INSERT INTO @leaderIds 
SELECT TOP 15 player_id FROM Players WHERE player_level >= 20 ORDER BY NEWID();

DECLARE @leaderId INT;

WHILE @g <= 15
BEGIN
    SELECT @leaderId = id FROM (
        SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS rn FROM @leaderIds
    ) t WHERE rn = @g;
    
    INSERT INTO Guilds (guild_name, created_date, leader_id, member_count, guild_level)
    VALUES (
        CASE @g
            WHEN 1  THEN 'Shadow Legion'
            WHEN 2  THEN 'Dragon Knights'
            WHEN 3  THEN 'Arcane Council'
            WHEN 4  THEN 'Iron Wolves'
            WHEN 5  THEN 'Storm Riders'
            WHEN 6  THEN 'Phoenix Rising'
            WHEN 7  THEN 'Void Walkers'
            WHEN 8  THEN 'Crystal Guard'
            WHEN 9  THEN 'Blood Ravens'
            WHEN 10 THEN 'Star Forged'
            WHEN 11 THEN 'Night Sentinels'
            WHEN 12 THEN 'Ember Blades'
            WHEN 13 THEN 'Frost Reapers'
            WHEN 14 THEN 'Thunder Clan'
            WHEN 15 THEN 'Mystic Order'
        END,
        DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 500, '2024-01-15'),
        @leaderId,
        0,  -- will update after members are added
        1 + ABS(CHECKSUM(NEWID())) % 10
    );
    SET @g = @g + 1;
END;

PRINT 'Guilds seeded: 15 rows';

-- ============================================================
-- GUILD_MEMBERS (~120 memberships)
-- ============================================================
-- Add leaders first
INSERT INTO GuildMembers (guild_id, player_id, joined_date, role)
SELECT g.guild_id, g.leader_id, g.created_date, 'Leader'
FROM Guilds g;

-- Add random members to guilds
DECLARE @gm INT = 1;
WHILE @gm <= 105
BEGIN
    BEGIN TRY
        INSERT INTO GuildMembers (guild_id, player_id, joined_date, role)
        SELECT TOP 1
            (SELECT TOP 1 guild_id FROM Guilds ORDER BY NEWID()),
            player_id,
            DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 300, '2024-03-01'),
            CASE WHEN ABS(CHECKSUM(NEWID())) % 10 = 0 THEN 'Officer' ELSE 'Member' END
        FROM Players 
        WHERE player_id NOT IN (SELECT player_id FROM GuildMembers)
        ORDER BY NEWID();
    END TRY
    BEGIN CATCH
        -- Skip duplicates
    END CATCH
    SET @gm = @gm + 1;
END;

-- Update guild member counts
UPDATE Guilds SET member_count = (
    SELECT COUNT(*) FROM GuildMembers gm WHERE gm.guild_id = Guilds.guild_id
);

PRINT 'Guild members seeded';

-- ============================================================
-- SESSIONS (~2000 sessions)
-- ============================================================
DECLARE @s INT = 1;
DECLARE @platforms TABLE (platform NVARCHAR(20));
INSERT INTO @platforms VALUES ('PC'),('PlayStation'),('Xbox'),('Mobile');

DECLARE @modes TABLE (game_mode NVARCHAR(30));
INSERT INTO @modes VALUES ('PvE'),('PvP'),('Raid'),('Exploration');

WHILE @s <= 2000
BEGIN
    DECLARE @sessPlayer INT = 1 + ABS(CHECKSUM(NEWID())) % 200;
    DECLARE @sessLogin DATETIME2 = DATEADD(
        MINUTE,
        -1 * ABS(CHECKSUM(NEWID())) % 525600,  -- random time within past year
        GETDATE()
    );
    DECLARE @sessDuration INT = CASE
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 40 THEN 5 + ABS(CHECKSUM(NEWID())) % 25    -- short session
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 80 THEN 30 + ABS(CHECKSUM(NEWID())) % 90   -- medium session
        ELSE 120 + ABS(CHECKSUM(NEWID())) % 180                                          -- long session
    END;
    
    INSERT INTO Sessions (player_id, login_time, logout_time, duration_minutes, platform, game_mode)
    VALUES (
        @sessPlayer,
        @sessLogin,
        DATEADD(MINUTE, @sessDuration, @sessLogin),
        @sessDuration,
        (SELECT TOP 1 platform FROM @platforms ORDER BY NEWID()),
        (SELECT TOP 1 game_mode FROM @modes ORDER BY NEWID())
    );
    SET @s = @s + 1;
END;

PRINT 'Sessions seeded: 2000 rows';

-- ============================================================
-- TRANSACTIONS (~800 transactions)
-- ============================================================
DECLARE @t INT = 1;
WHILE @t <= 800
BEGIN
    DECLARE @txnPlayer INT = 1 + ABS(CHECKSUM(NEWID())) % 200;
    DECLARE @txnItem INT = 1 + ABS(CHECKSUM(NEWID())) % 40;
    DECLARE @currType NVARCHAR(10) = CASE
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 60 THEN 'GOLD'
        WHEN ABS(CHECKSUM(NEWID())) % 100 < 85 THEN 'GEM'
        ELSE 'USD'
    END;
    
    DECLARE @txnAmount DECIMAL(10,2);
    SELECT @txnAmount = CASE @currType
        WHEN 'GOLD' THEN base_price
        WHEN 'GEM'  THEN base_price * 0.1
        WHEN 'USD'  THEN base_price * 0.01
    END FROM Items WHERE item_id = @txnItem;
    
    INSERT INTO Transactions (player_id, item_id, transaction_date, currency_type, amount, quantity)
    VALUES (
        @txnPlayer,
        @txnItem,
        DATEADD(DAY, -1 * ABS(CHECKSUM(NEWID())) % 365, GETDATE()),
        @currType,
        @txnAmount,
        1 + ABS(CHECKSUM(NEWID())) % 3
    );
    SET @t = @t + 1;
END;

PRINT 'Transactions seeded: 800 rows';

-- ============================================================
-- MATCH_RESULTS & MATCH_PLAYERS (~300 matches)
-- ============================================================
DECLARE @m INT = 1;
DECLARE @maps TABLE (map_name NVARCHAR(50));
INSERT INTO @maps VALUES 
('Crimson Arena'),('Frozen Wastes'),('Sky Citadel'),('Shadow Keep'),
('Dragon Peak'),('Sunken Ruins'),('Volcanic Pit'),('Crystal Caverns');

DECLARE @pvpModes TABLE (mode NVARCHAR(30));
INSERT INTO @pvpModes VALUES ('Arena'),('BattleRoyale'),('TeamDeathmatch');

WHILE @m <= 300
BEGIN
    DECLARE @matchDate DATETIME2 = DATEADD(
        MINUTE, -1 * ABS(CHECKSUM(NEWID())) % 525600, GETDATE()
    );
    DECLARE @matchDuration INT = 5 + ABS(CHECKSUM(NEWID())) % 40;
    
    INSERT INTO MatchResults (match_date, game_mode, duration_minutes, map_name)
    VALUES (
        @matchDate,
        (SELECT TOP 1 mode FROM @pvpModes ORDER BY NEWID()),
        @matchDuration,
        (SELECT TOP 1 map_name FROM @maps ORDER BY NEWID())
    );
    
    DECLARE @matchId INT = SCOPE_IDENTITY();
    
    -- Add 2-8 players per match
    DECLARE @numPlayers INT = 2 + ABS(CHECKSUM(NEWID())) % 7;
    DECLARE @p INT = 1;
    
    WHILE @p <= @numPlayers
    BEGIN
        BEGIN TRY
            DECLARE @mpPlayer INT = 1 + ABS(CHECKSUM(NEWID())) % 200;
            DECLARE @kills INT = ABS(CHECKSUM(NEWID())) % 15;
            DECLARE @deaths INT = ABS(CHECKSUM(NEWID())) % 10;
            DECLARE @assists INT = ABS(CHECKSUM(NEWID())) % 12;
            
            INSERT INTO MatchPlayers (match_id, player_id, team, kills, deaths, assists, damage_dealt, score, result)
            VALUES (
                @matchId,
                @mpPlayer,
                CASE WHEN @p % 2 = 0 THEN 'Alpha' ELSE 'Bravo' END,
                @kills,
                @deaths,
                @assists,
                (@kills * 500 + @assists * 200 + ABS(CHECKSUM(NEWID())) % 2000),
                (@kills * 100 + @assists * 50 - @deaths * 25),
                CASE WHEN @p % 2 = 0 THEN 'Win' ELSE 'Loss' END
            );
        END TRY
        BEGIN CATCH
            -- Skip duplicate player in same match
        END CATCH
        SET @p = @p + 1;
    END;
    
    SET @m = @m + 1;
END;

PRINT 'Matches seeded: 300 rows';

-- ============================================================
-- PLAYER_ACHIEVEMENTS (~500 earned achievements)
-- ============================================================
DECLARE @a INT = 1;
WHILE @a <= 500
BEGIN
    BEGIN TRY
        INSERT INTO PlayerAchievements (player_id, achievement_id, earned_date)
        VALUES (
            1 + ABS(CHECKSUM(NEWID())) % 200,
            1 + ABS(CHECKSUM(NEWID())) % 20,
            DATEADD(DAY, -1 * ABS(CHECKSUM(NEWID())) % 500, GETDATE())
        );
    END TRY
    BEGIN CATCH
        -- Skip duplicate player+achievement
    END CATCH
    SET @a = @a + 1;
END;

PRINT 'Achievements seeded';

-- ============================================================
-- DAILY_LOGINS (populate for retention analysis)
-- ============================================================
DECLARE @dl INT = 1;
WHILE @dl <= 3000
BEGIN
    BEGIN TRY
        INSERT INTO DailyLogins (player_id, login_date)
        VALUES (
            1 + ABS(CHECKSUM(NEWID())) % 200,
            DATEADD(DAY, -1 * ABS(CHECKSUM(NEWID())) % 365, CAST(GETDATE() AS DATE))
        );
    END TRY
    BEGIN CATCH
        -- Skip duplicates
    END CATCH
    SET @dl = @dl + 1;
END;

PRINT 'Daily logins seeded';

-- ============================================================
-- VERIFICATION: Row counts for all tables
-- ============================================================
SELECT 'Players' AS TableName, COUNT(*) AS [RowCount] FROM Players
UNION ALL SELECT 'Guilds', COUNT(*) FROM Guilds
UNION ALL SELECT 'GuildMembers', COUNT(*) FROM GuildMembers
UNION ALL SELECT 'Sessions', COUNT(*) FROM Sessions
UNION ALL SELECT 'Items', COUNT(*) FROM Items
UNION ALL SELECT 'Transactions', COUNT(*) FROM Transactions
UNION ALL SELECT 'MatchResults', COUNT(*) FROM MatchResults
UNION ALL SELECT 'MatchPlayers', COUNT(*) FROM MatchPlayers
UNION ALL SELECT 'Achievements', COUNT(*) FROM Achievements
UNION ALL SELECT 'PlayerAchievements', COUNT(*) FROM PlayerAchievements
UNION ALL SELECT 'DailyLogins', COUNT(*) FROM DailyLogins
ORDER BY TableName;