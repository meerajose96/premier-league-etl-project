
USE FootballDB;
GO

/* =========================================================
   FOOTBALL ANALYTICS PROJECT
   DATA VALIDATION - PREMIER LEAGUE 2024
   Tables: Fixtures, Teams, Standings
   ========================================================= */


/* =========================================================
   1. INSPECT TABLE STRUCTURE
   ========================================================= */

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN ('Standings', 'Fixtures', 'Teams')
ORDER BY TABLE_NAME, ORDINAL_POSITION;


/* =========================================================
   2. FIXTURES TABLE VALIDATION
   ========================================================= */

-- 2.1 Total rows, unique IDs, and missing IDs

SELECT
    COUNT(*) AS total_fixtures,
    COUNT(DISTINCT fixture_id) AS unique_fixture_ids,
    SUM(CASE WHEN fixture_id IS NULL
        THEN 1 ELSE 0 END) AS missing_fixture_ids
FROM dbo.Fixtures;


-- 2.2 Duplicate fixture IDs

SELECT
    fixture_id,
    COUNT(*) AS occurrences
FROM dbo.Fixtures
GROUP BY fixture_id
HAVING COUNT(*) > 1;


-- 2.3 Missing values in important columns

SELECT
    SUM(CASE WHEN fixture_date IS NULL
        THEN 1 ELSE 0 END) AS missing_fixture_dates,

    SUM(CASE WHEN fixture_status_short IS NULL
        OR LTRIM(RTRIM(fixture_status_short)) = ''
        THEN 1 ELSE 0 END) AS missing_statuses,

    SUM(CASE WHEN teams_home_id IS NULL
        THEN 1 ELSE 0 END) AS missing_home_team_ids,

    SUM(CASE WHEN teams_away_id IS NULL
        THEN 1 ELSE 0 END) AS missing_away_team_ids,

    SUM(CASE WHEN teams_home_name IS NULL
        OR LTRIM(RTRIM(teams_home_name)) = ''
        THEN 1 ELSE 0 END) AS missing_home_team_names,

    SUM(CASE WHEN teams_away_name IS NULL
        OR LTRIM(RTRIM(teams_away_name)) = ''
        THEN 1 ELSE 0 END) AS missing_away_team_names,

    SUM(CASE WHEN goals_home IS NULL
        THEN 1 ELSE 0 END) AS missing_home_scores,

    SUM(CASE WHEN goals_away IS NULL
        THEN 1 ELSE 0 END) AS missing_away_scores,

    SUM(CASE WHEN total_goals IS NULL
        THEN 1 ELSE 0 END) AS missing_total_goals,

    SUM(CASE WHEN goal_difference IS NULL
        THEN 1 ELSE 0 END) AS missing_goal_differences
FROM dbo.Fixtures;


-- 2.4 Fixture status distribution

SELECT
    fixture_status_short,
    COUNT(*) AS fixture_count
FROM dbo.Fixtures
GROUP BY fixture_status_short
ORDER BY fixture_count DESC;


-- 2.5 Score, total-goals, and goal-difference validation

SELECT
    fixture_id,
    goals_home,
    goals_away,
    total_goals,
    goal_difference
FROM dbo.Fixtures
WHERE goals_home IS NULL
   OR goals_away IS NULL
   OR goals_home < 0
   OR goals_away < 0
   OR total_goals IS NULL
   OR total_goals <> goals_home + goals_away
   OR goal_difference IS NULL
   OR goal_difference <> goals_home - goals_away;


-- 2.6 Home and away team IDs must exist in Teams

SELECT
    f.fixture_id,
    f.teams_home_id,
    f.teams_away_id
FROM dbo.Fixtures AS f
LEFT JOIN dbo.Teams AS h
    ON f.teams_home_id = h.team_id
LEFT JOIN dbo.Teams AS a
    ON f.teams_away_id = a.team_id
WHERE h.team_id IS NULL
   OR a.team_id IS NULL;


-- 2.7 Fixture team names must match Teams

SELECT
    f.fixture_id,
    f.teams_home_name,
    h.team_name AS expected_home_name,
    f.teams_away_name,
    a.team_name AS expected_away_name
FROM dbo.Fixtures AS f
LEFT JOIN dbo.Teams AS h
    ON f.teams_home_id = h.team_id
LEFT JOIN dbo.Teams AS a
    ON f.teams_away_id = a.team_id
WHERE
    (h.team_id IS NOT NULL AND
        (f.teams_home_name IS NULL
         OR f.teams_home_name <> h.team_name))
    OR
    (a.team_id IS NOT NULL AND
        (f.teams_away_name IS NULL
         OR f.teams_away_name <> a.team_name));


-- 2.8 A team cannot play itself

SELECT
    fixture_id,
    teams_home_id,
    teams_away_id
FROM dbo.Fixtures
WHERE teams_home_id = teams_away_id;


/* =========================================================
   3. TEAMS TABLE VALIDATION
   ========================================================= */

-- 3.1 Row counts and missing values

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT team_id) AS unique_team_ids,

    SUM(CASE WHEN team_id IS NULL
        THEN 1 ELSE 0 END) AS missing_team_ids,

    SUM(CASE WHEN team_name IS NULL
        OR LTRIM(RTRIM(team_name)) = ''
        THEN 1 ELSE 0 END) AS missing_team_names,

    SUM(CASE WHEN team_code IS NULL
        OR LTRIM(RTRIM(team_code)) = ''
        THEN 1 ELSE 0 END) AS missing_team_codes,

    SUM(CASE WHEN team_country IS NULL
        OR LTRIM(RTRIM(team_country)) = ''
        THEN 1 ELSE 0 END) AS missing_countries,

    SUM(CASE WHEN team_founded IS NULL
        THEN 1 ELSE 0 END) AS missing_founding_years,

    SUM(CASE WHEN team_logo IS NULL
        OR LTRIM(RTRIM(team_logo)) = ''
        THEN 1 ELSE 0 END) AS missing_logos,

    SUM(CASE WHEN venue_id IS NULL
        THEN 1 ELSE 0 END) AS missing_venue_ids,

    SUM(CASE WHEN venue_name IS NULL
        OR LTRIM(RTRIM(venue_name)) = ''
        THEN 1 ELSE 0 END) AS missing_venue_names,

    SUM(CASE WHEN venue_city IS NULL
        OR LTRIM(RTRIM(venue_city)) = ''
        THEN 1 ELSE 0 END) AS missing_venue_cities,

    SUM(CASE WHEN venue_capacity IS NULL
        THEN 1 ELSE 0 END) AS missing_venue_capacities
FROM dbo.Teams;


-- 3.2 Duplicate team IDs

SELECT
    team_id,
    COUNT(*) AS occurrences
FROM dbo.Teams
GROUP BY team_id
HAVING COUNT(*) > 1;


-- 3.3 Duplicate team names

SELECT
    team_name,
    COUNT(*) AS occurrences
FROM dbo.Teams
GROUP BY team_name
HAVING COUNT(*) > 1;


-- 3.4 Check potentially invalid team attributes

SELECT *
FROM dbo.Teams
WHERE team_founded IS NOT NULL
  AND (team_founded < 1800
       OR team_founded > YEAR(GETDATE()));

SELECT *
FROM dbo.Teams
WHERE venue_capacity < 0;


/* =========================================================
   4. STANDINGS TABLE VALIDATION
   ========================================================= */

-- 4.1 Row counts and missing important values

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT team_id) AS unique_team_ids,

    SUM(CASE WHEN team_id IS NULL
        THEN 1 ELSE 0 END) AS missing_team_ids,

    SUM(CASE WHEN team_name IS NULL
        OR LTRIM(RTRIM(team_name)) = ''
        THEN 1 ELSE 0 END) AS missing_team_names,

    SUM(CASE WHEN [rank] IS NULL
        THEN 1 ELSE 0 END) AS missing_ranks,

    SUM(CASE WHEN points IS NULL
        THEN 1 ELSE 0 END) AS missing_points,

    SUM(CASE WHEN goalsdiff IS NULL
        THEN 1 ELSE 0 END) AS missing_goal_difference,

    SUM(CASE WHEN all_played IS NULL
        OR all_win IS NULL
        OR all_draw IS NULL
        OR all_lose IS NULL
        OR all_goals_for IS NULL
        OR all_goals_against IS NULL
        THEN 1 ELSE 0 END) AS missing_statistics
FROM dbo.Standings;


-- 4.2 Duplicate team IDs

SELECT
    team_id,
    COUNT(*) AS occurrences
FROM dbo.Standings
GROUP BY team_id
HAVING COUNT(*) > 1;


-- 4.3 Duplicate ranks

SELECT
    [rank],
    COUNT(*) AS occurrences
FROM dbo.Standings
GROUP BY [rank]
HAVING COUNT(*) > 1;


-- 4.4 Duplicate team names

SELECT
    team_name,
    COUNT(*) AS occurrences
FROM dbo.Standings
GROUP BY team_name
HAVING COUNT(*) > 1;


-- 4.5 Invalid or inconsistent statistics

SELECT
    team_id,
    team_name,
    [rank],
    all_played,
    all_win,
    all_draw,
    all_lose,
    points,
    goalsdiff,
    all_goals_for,
    all_goals_against
FROM dbo.Standings
WHERE
    [rank] < 1
    OR points < 0
    OR all_played < 0
    OR all_win < 0
    OR all_draw < 0
    OR all_lose < 0
    OR all_goals_for < 0
    OR all_goals_against < 0
    OR all_win + all_draw + all_lose <> all_played
    OR points <> (all_win * 3 + all_draw)
    OR goalsdiff <> (all_goals_for - all_goals_against);


-- 4.6 Expected league ranks: 1 to 20

SELECT [rank], team_id, team_name
FROM dbo.Standings
WHERE [rank] < 1 OR [rank] > 20;


/* =========================================================
   5. CROSS-TABLE CONSISTENCY
   ========================================================= */

-- 5.1 Standings and Teams: IDs and names must match

SELECT
    COALESCE(s.team_id, t.team_id) AS team_id,
    s.team_name AS standings_team,
    t.team_name AS teams_table_name
FROM dbo.Standings AS s
FULL OUTER JOIN dbo.Teams AS t
    ON s.team_id = t.team_id
WHERE s.team_id IS NULL
   OR t.team_id IS NULL
   OR s.team_name <> t.team_name;


/* =========================================================
   6. AGGREGATE COMPARISON: FIXTURES VS STANDINGS
   ========================================================= */

-- This compares match-derived results against standings.
-- The standings table is for the completed 2024 league season.

WITH MatchStats AS
(
    SELECT
        team_id,
        SUM(played) AS played,
        SUM(wins) AS wins,
        SUM(draws) AS draws,
        SUM(losses) AS losses,
        SUM(goals_for) AS goals_for,
        SUM(goals_against) AS goals_against
    FROM
    (
        -- Home team perspective
        SELECT
            teams_home_id AS team_id,
            1 AS played,
            CASE WHEN goals_home > goals_away
                THEN 1 ELSE 0 END AS wins,
            CASE WHEN goals_home = goals_away
                THEN 1 ELSE 0 END AS draws,
            CASE WHEN goals_home < goals_away
                THEN 1 ELSE 0 END AS losses,
            goals_home AS goals_for,
            goals_away AS goals_against
        FROM dbo.Fixtures
        WHERE fixture_status_short = 'FT'

        UNION ALL

        -- Away team perspective
        SELECT
            teams_away_id AS team_id,
            1 AS played,
            CASE WHEN goals_away > goals_home
                THEN 1 ELSE 0 END AS wins,
            CASE WHEN goals_away = goals_home
                THEN 1 ELSE 0 END AS draws,
            CASE WHEN goals_away < goals_home
                THEN 1 ELSE 0 END AS losses,
            goals_away AS goals_for,
            goals_home AS goals_against
        FROM dbo.Fixtures
        WHERE fixture_status_short = 'FT'
    ) AS TeamMatchResults
    GROUP BY team_id
)
SELECT
    s.team_id,
    s.team_name,

    s.all_played AS standings_played,
    m.played AS fixture_played,

    s.all_win AS standings_wins,
    m.wins AS fixture_wins,

    s.all_draw AS standings_draws,
    m.draws AS fixture_draws,

    s.all_lose AS standings_losses,
    m.losses AS fixture_losses,

    s.all_goals_for AS standings_goals_for,
    m.goals_for AS fixture_goals_for,

    s.all_goals_against AS standings_goals_against,
    m.goals_against AS fixture_goals_against

FROM dbo.Standings AS s
LEFT JOIN MatchStats AS m
    ON s.team_id = m.team_id
WHERE
    s.all_played <> m.played
    OR s.all_win <> m.wins
    OR s.all_draw <> m.draws
    OR s.all_lose <> m.losses
    OR s.all_goals_for <> m.goals_for
    OR s.all_goals_against <> m.goals_against
    OR m.team_id IS NULL;
GO

/*======================================================
1. CREATING MatchDetails_view table
========================================================*/

CREATE VIEW MatchDetails_view
AS
SELECT
    fixture_id,
    fixture_date,
    fixture_venue_name,
    league_round,
    teams_home_id AS home_team_id,
    teams_home_name AS home_team,
    teams_away_id AS away_team_id,
    teams_away_name AS away_team,
    goals_home,
    goals_away,
    total_goals,
    goals_home - goals_away AS home_goal_difference,
    CASE
        WHEN goals_home > goals_away THEN 'Home Win'
        WHEN goals_home < goals_away THEN 'Away Win'
        ELSE 'Draw'
    END AS match_result
FROM dbo.Fixtures
WHERE fixture_status_short = 'FT';
GO

-- Test the new view
SELECT TOP (20) *
FROM MatchDetails_view
ORDER BY fixture_date;
GO

-- Check the total number of completed matches
SELECT COUNT(*) AS completed_matches
FROM MatchDetails_view;
GO

/*===================================================
2. CREATING TeamPerformance_view table
=====================================================*/

CREATE VIEW TeamPerformance_view
AS

WITH TeamMatchResults AS
(
    -- Home-team results
    SELECT
        teams_home_id AS team_id,
        teams_home_name AS team_name,
        goals_home AS goals_for,
        goals_away AS goals_against,
        CASE
            WHEN goals_home > goals_away THEN 'Win'
            WHEN goals_home = goals_away THEN 'Draw'
            ELSE 'Loss'
        END AS result
    FROM dbo.Fixtures
    WHERE fixture_status_short = 'FT'

    UNION ALL

    -- Away-team results
    SELECT
        teams_away_id AS team_id,
        teams_away_name AS team_name,
        goals_away AS goals_for,
        goals_home AS goals_against,
        CASE
            WHEN goals_away > goals_home THEN 'Win'
            WHEN goals_away = goals_home THEN 'Draw'
            ELSE 'Loss'
        END AS result
    FROM dbo.Fixtures
    WHERE fixture_status_short = 'FT'
)

SELECT
    team_id,
    team_name,
    COUNT(*) AS matches_played,
    SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN result = 'Draw' THEN 1 ELSE 0 END) AS draws,
    SUM(CASE WHEN result = 'Loss' THEN 1 ELSE 0 END) AS losses,
    SUM(goals_for) AS goals_for,
    SUM(goals_against) AS goals_against,
    SUM(goals_for - goals_against) AS goal_difference,
    SUM(
        CASE
            WHEN result = 'Win' THEN 3
            WHEN result = 'Draw' THEN 1
            ELSE 0
        END
    ) AS calculated_points
FROM TeamMatchResults
GROUP BY team_id, team_name;
GO

-- Test the view
SELECT *
FROM TeamPerformance_view
ORDER BY calculated_points DESC, goal_difference DESC;
GO

/*===================================================
3. CREATING HomeAwayPerformance_view table
=====================================================*/

CREATE VIEW HomeAwayPerformance_view
AS

WITH TeamMatchResults AS
(
    -- Home-team performance
    SELECT
        teams_home_id AS team_id,
        teams_home_name AS team_name,
        'Home' AS venue_type,
        goals_home AS goals_for,
        goals_away AS goals_against,
        CASE
            WHEN goals_home > goals_away THEN 'Win'
            WHEN goals_home = goals_away THEN 'Draw'
            ELSE 'Loss'
        END AS result
    FROM dbo.Fixtures
    WHERE fixture_status_short = 'FT'

    UNION ALL

    -- Away-team performance
    SELECT
        teams_away_id AS team_id,
        teams_away_name AS team_name,
        'Away' AS venue_type,
        goals_away AS goals_for,
        goals_home AS goals_against,
        CASE
            WHEN goals_away > goals_home THEN 'Win'
            WHEN goals_away = goals_home THEN 'Draw'
            ELSE 'Loss'
        END AS result
    FROM dbo.Fixtures
    WHERE fixture_status_short = 'FT'
)

SELECT
    team_id,
    team_name,
    venue_type,
    COUNT(*) AS matches_played,
    SUM(CASE WHEN result = 'Win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN result = 'Draw' THEN 1 ELSE 0 END) AS draws,
    SUM(CASE WHEN result = 'Loss' THEN 1 ELSE 0 END) AS losses,
    SUM(goals_for) AS goals_for,
    SUM(goals_against) AS goals_against,
    SUM(goals_for - goals_against) AS goal_difference,
    SUM(
        CASE
            WHEN result = 'Win' THEN 3
            WHEN result = 'Draw' THEN 1
            ELSE 0
        END
    ) AS calculated_points
FROM TeamMatchResults
GROUP BY
    team_id,
    team_name,
    venue_type;
GO

-- Test the view
SELECT *
FROM HomeAwayPerformance_view
ORDER BY team_name, venue_type;
GO

/*=====================================================
4. CREATING TeamGoalAnalysis_view table
=======================================================*/

CREATE VIEW TeamGoalAnalysis_view
AS

WITH TeamMatchResults AS
(
    SELECT
        teams_home_id AS team_id,
        teams_home_name AS team_name,
        goals_home AS goals_for,
        goals_away AS goals_against
    FROM dbo.Fixtures
    WHERE fixture_status_short = 'FT'

    UNION ALL

    SELECT
        teams_away_id AS team_id,
        teams_away_name AS team_name,
        goals_away AS goals_for,
        goals_home AS goals_against
    FROM dbo.Fixtures
    WHERE fixture_status_short = 'FT'
)

SELECT
    team_id,
    team_name,
    COUNT(*) AS matches_played,
    SUM(goals_for) AS total_goals_scored,
    SUM(goals_against) AS total_goals_conceded,
    SUM(goals_for - goals_against) AS goal_difference,
    SUM(CASE WHEN goals_against = 0 THEN 1 ELSE 0 END)
        AS clean_sheets,
    SUM(CASE WHEN goals_for = 0 THEN 1 ELSE 0 END)
        AS matches_without_scoring,
    CAST(
        1.0 * SUM(goals_for) / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS average_goals_scored_per_match,
    CAST(
        1.0 * SUM(goals_against) / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS average_goals_conceded_per_match
FROM TeamMatchResults
GROUP BY
    team_id,
    team_name;
GO

-- Test the view
SELECT *
FROM TeamGoalAnalysis_view
ORDER BY total_goals_scored DESC;
GO

/*================================================
VERIFYING DATABASE OBJECTS
==================================================*/

SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (
      'Standings',
      'Fixtures',
      'Teams',
      'MatchDetails_view',
      'TeamPerformance_view',
      'HomeAwayPerformance_view',
      'TeamGoalAnalysis_view'
  )
ORDER BY TABLE_TYPE, TABLE_NAME;
