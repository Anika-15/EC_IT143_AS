/*****************************************************************************************************************
NAME:    EC_IT143_W5.2_Netball_xx.sql
AUTHOR:  [Anika Saidi] ([AS])
DATE:    2026-11-28
PROJECT: IT 143 - Final Project: My Communities Analysis - Create Answers (Netball)

DESCRIPTION:
    Answers four analytical questions about the Netball community data set using T-SQL queries
    in SQL Server Management Studio (SSMS), including at least one question authored by a classmate.
******************************************************************************************************************/

USE EC_IT143_DA;
GO

-- ================================================================================================================
-- Q1 (Author: [Anika Saidi])
-- Question: Which netball teams have the highest total goals scored across all recorded matches, and what is
--           their average goals per match?
-- ================================================================================================================
SELECT
    team_name,
    COUNT(*) AS matches_played,
    SUM(goals_scored) AS total_goals_scored,
    CAST(AVG(CAST(goals_scored AS DECIMAL(10, 2))) AS DECIMAL(10, 2)) AS avg_goals_per_match
FROM dbo.Netball_Matches
GROUP BY team_name
ORDER BY total_goals_scored DESC, avg_goals_per_match DESC;
GO

-- ================================================================================================================
-- Q2 (Author: [Anika Saidi])
-- Question: What is the win/loss/draw record and net goal differential for each netball team?
-- ================================================================================================================
WITH MatchOutcomes AS (
    SELECT
        team_name,
        goals_scored,
        goals_conceded,
        (goals_scored - goals_conceded) AS goal_differential,
        CASE
            WHEN goals_scored > goals_conceded THEN 'Win'
            WHEN goals_scored < goals_conceded THEN 'Loss'
            ELSE 'Draw'
        END AS match_result
    FROM dbo.Netball_Matches
)
SELECT
    team_name,
    SUM(CASE WHEN match_result = 'Win' THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN match_result = 'Loss' THEN 1 ELSE 0 END) AS losses,
    SUM(CASE WHEN match_result = 'Draw' THEN 1 ELSE 0 END) AS draws,
    SUM(goal_differential) AS net_goal_differential
FROM MatchOutcomes
GROUP BY team_name
ORDER BY wins DESC, net_goal_differential DESC;
GO

-- ================================================================================================================
-- Q3 (Author: [Destin Okoutounadja])
-- Question: Which netball teams improved their scoring average in the second half of the season compared to
--           their first half?
-- ================================================================================================================
WITH RankedMatches AS (
    SELECT
        team_name,
        match_date,
        goals_scored,
        NTILE(2) OVER (PARTITION BY team_name ORDER BY match_date) AS season_half
    FROM dbo.Netball_Matches
)
SELECT
    team_name,
    CAST(AVG(CASE WHEN season_half = 1 THEN CAST(goals_scored AS DECIMAL(10, 2)) END) AS DECIMAL(10, 2)) AS first_half_avg,
    CAST(AVG(CASE WHEN season_half = 2 THEN CAST(goals_scored AS DECIMAL(10, 2)) END) AS DECIMAL(10, 2)) AS second_half_avg,
    CAST(
        AVG(CASE WHEN season_half = 2 THEN CAST(goals_scored AS DECIMAL(10, 2)) END) -
        AVG(CASE WHEN season_half = 1 THEN CAST(goals_scored AS DECIMAL(10, 2)) END)
        AS DECIMAL(10, 2)
    ) AS scoring_improvement
FROM RankedMatches
GROUP BY team_name
HAVING AVG(CASE WHEN season_half = 2 THEN CAST(goals_scored AS DECIMAL(10, 2)) END)
     > AVG(CASE WHEN season_half = 1 THEN CAST(goals_scored AS DECIMAL(10, 2)) END)
ORDER BY scoring_improvement DESC;
GO

-- ================================================================================================================
-- Q4 (Author: [Anika Saidi])
-- Question: Which home courts or match days see the highest average combined goals (high-scoring games)?
-- ================================================================================================================
SELECT
    venue_name,
    COUNT(*) AS total_games,
    CAST(AVG(CAST((goals_scored + goals_conceded) AS DECIMAL(10, 2))) AS DECIMAL(10, 2)) AS avg_combined_goals
FROM dbo.Netball_Matches
GROUP BY venue_name
ORDER BY avg_combined_goals DESC;
GO