-- Create the database for the IPL 2025 analytics project
CREATE DATABASE ipl_2025_analysis;

-- Select the database for subsequent SQL operations
USE ipl_2025_analysis;
-- Check the number of records in each imported table
SELECT 'deliveries' AS table_name, COUNT(*) AS total_rows
FROM deliveries
UNION ALL
SELECT 'matches', COUNT(*)
FROM matches
UNION ALL
SELECT 'orange_cap', COUNT(*)
FROM orange_cap
UNION ALL
SELECT 'purple_cap', COUNT(*)
FROM purple_cap;
-- Generate the expected match IDs from 1 to 74
WITH RECURSIVE expected_ids AS (
    SELECT 1 AS match_id
    UNION ALL
    SELECT match_id + 1
    FROM expected_ids
    WHERE match_id < 74)
-- Find match IDs that are missing from the imported table
SELECT e.match_id AS missing_match_id
FROM expected_ids e
LEFT JOIN matches m
    ON e.match_id = m.match_id
WHERE m.match_id IS NULL
ORDER BY e.match_id;
-- Check the matches table's column names and data types
DESCRIBE matches;

-- Create a temporary staging table with all columns as TEXT
CREATE TABLE matches_staging (
    match_id TEXT,
    date TEXT,
    venue TEXT,
    team1 TEXT,
    team2 TEXT,
    stage TEXT,
    toss_winner TEXT,
    toss_decision TEXT,
    first_ings_score TEXT,
    first_ings_wkts TEXT,
    second_ings_score TEXT,
    second_ings_wkts TEXT,
    match_result TEXT,
    match_winner TEXT,
    wb_runs TEXT,
    wb_wickets TEXT,
    balls_left TEXT,
    player_of_the_match TEXT,
    top_scorer TEXT,
    highscore TEXT,
    best_bowling TEXT,
    best_bowling_figure TEXT,
    super_over_result TEXT,
    incomplete_match_data TEXT,
    venue_original TEXT
);
-- Verify the number of records in the staging table
SELECT COUNT(*) AS total_rows
FROM matches_staging;
-- Clear the incomplete original matches table
TRUNCATE TABLE matches;

-- Transfer all 74 records from the staging table
INSERT INTO matches
SELECT
    CAST(NULLIF(match_id, '') AS UNSIGNED),
    date,
    venue,
    team1,
    team2,
    stage,
    toss_winner,
    toss_decision,
    CAST(NULLIF(first_ings_score, '') AS DECIMAL(10,2)),
    CAST(NULLIF(first_ings_wkts, '') AS DECIMAL(10,2)),
    CAST(NULLIF(second_ings_score, '') AS DECIMAL(10,2)),
    CAST(NULLIF(second_ings_wkts, '') AS DECIMAL(10,2)),
    match_result,
    match_winner,
    wb_runs,
    wb_wickets,
    CAST(NULLIF(balls_left, '') AS DECIMAL(10,2)),
    player_of_the_match,
    top_scorer,
    CAST(NULLIF(highscore, '') AS DECIMAL(10,2)),
    best_bowling,
    best_bowling_figure,
    super_over_result,
    incomplete_match_data,
    venue_original
FROM matches_staging;

-- Verify the final row count
SELECT COUNT(*) AS total_rows
FROM matches;
-- Confirm that all three incomplete matches are present
SELECT
    match_id,
    match_result,
    first_ings_score,
    second_ings_score,
    incomplete_match_data
FROM matches
WHERE match_id IN (44, 55, 58)
ORDER BY match_id;

-- Remove the temporary staging table
DROP TABLE matches_staging;

-- Confirm the final matches table still contains 74 records
SELECT COUNT(*) AS total_matches
FROM matches;
-- Validate the final row counts of all four IPL 2025 tables
SELECT 'deliveries' AS table_name, COUNT(*) AS total_rows FROM deliveries
UNION ALL
SELECT 'matches', COUNT(*) FROM matches
UNION ALL
SELECT 'orange_cap', COUNT(*) FROM orange_cap
UNION ALL
SELECT 'purple_cap', COUNT(*) FROM purple_cap;

-- Check how many matches have delivery records
SELECT
    COUNT(*) AS total_matches,
    SUM(CASE WHEN d.match_id IS NOT NULL THEN 1 ELSE 0 END) AS matches_with_deliveries,
    SUM(CASE WHEN d.match_id IS NULL THEN 1 ELSE 0 END) AS matches_without_deliveries
FROM matches m
LEFT JOIN (
    -- Get the distinct match IDs available in deliveries
    SELECT DISTINCT match_id
    FROM deliveries
) d
ON m.match_id = d.match_id;
-- Find delivery records whose match_id does not exist in matches
SELECT
    COUNT(*) AS unmatched_delivery_rows
FROM deliveries d
LEFT JOIN matches m
    ON d.match_id = m.match_id
WHERE m.match_id IS NULL;
-- Analyze team batting performance in regular innings only
SELECT
    batting_team,
    COUNT(DISTINCT CONCAT(match_id, '_', innings)) AS innings_played,
    SUM(total_runs) AS total_runs,
    ROUND(
        SUM(total_runs) / COUNT(DISTINCT CONCAT(match_id, '_', innings)),
        2
    ) AS average_runs_per_innings,
    ROUND(
        SUM(total_runs) * 6.0 / SUM(
            CASE WHEN legal_delivery = 1 THEN 1 ELSE 0 END
        ),
        2
    ) AS batting_run_rate
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY batting_team
ORDER BY total_runs DESC;
-- Inspect the data type of the legal_delivery column
DESCRIBE deliveries;

-- Check how legal_delivery values are stored in MySQL
SELECT
    legal_delivery,
    COUNT(*) AS total_deliveries
FROM deliveries
GROUP BY legal_delivery;

-- Calculate team batting performance using text-based legal_delivery values
SELECT
    batting_team,
    COUNT(DISTINCT CONCAT(match_id, '_', innings)) AS innings_played,
    SUM(total_runs) AS total_runs,
    ROUND(
        SUM(total_runs) / COUNT(DISTINCT CONCAT(match_id, '_', innings)),
        2
    ) AS average_runs_per_innings,
    ROUND(
        SUM(total_runs) * 6.0 /
        SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
        2
    ) AS batting_run_rate
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY batting_team
ORDER BY total_runs DESC;

-- Find the top 10 highest-scoring regular innings
SELECT
    match_id,
    batting_team,
    bowling_team,
    innings,
    SUM(total_runs) AS innings_total
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY
    match_id,
    batting_team,
    bowling_team,
    innings
ORDER BY innings_total DESC
LIMIT 10;
-- Analyze boundaries scored by each team in regular innings
SELECT
    batting_team,
    SUM(CASE WHEN runs_of_bat = 4 THEN 1 ELSE 0 END) AS total_fours,
    SUM(CASE WHEN runs_of_bat = 6 THEN 1 ELSE 0 END) AS total_sixes,
    SUM(CASE WHEN runs_of_bat IN (4, 6) THEN 1 ELSE 0 END) AS total_boundaries,
    SUM(CASE
        WHEN runs_of_bat = 4 THEN 4
        WHEN runs_of_bat = 6 THEN 6
        ELSE 0
    END) AS boundary_runs
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY batting_team
ORDER BY boundary_runs DESC;
-- Calculate the percentage of team runs scored through boundaries
SELECT
    batting_team,
    SUM(total_runs) AS total_runs,
    SUM(
        CASE
            WHEN runs_of_bat = 4 THEN 4
            WHEN runs_of_bat = 6 THEN 6
            ELSE 0
        END
    ) AS boundary_runs,
    ROUND(
        SUM(
            CASE
                WHEN runs_of_bat = 4 THEN 4
                WHEN runs_of_bat = 6 THEN 6
                ELSE 0
            END
        ) * 100.0 / SUM(total_runs),
        2
    ) AS boundary_run_percentage
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY batting_team
ORDER BY boundary_run_percentage DESC;
-- Compare team scoring averages in first and second innings
SELECT
    batting_team,
    ROUND(
        SUM(CASE WHEN innings = 1 THEN total_runs ELSE 0 END) /
        NULLIF(COUNT(DISTINCT CASE WHEN innings = 1
            THEN match_id END), 0),
        2
    ) AS first_innings_average,
    ROUND(
        SUM(CASE WHEN innings = 2 THEN total_runs ELSE 0 END) /
        NULLIF(COUNT(DISTINCT CASE WHEN innings = 2
            THEN match_id END), 0),
        2
    ) AS second_innings_average
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY batting_team
ORDER BY first_innings_average DESC;
-- Compare scoring performance across the three match phases
SELECT
    CASE
        WHEN FLOOR(`over`) BETWEEN 0 AND 5 THEN 'Powerplay'
        WHEN FLOOR(`over`) BETWEEN 6 AND 14 THEN 'Middle'
        WHEN FLOOR(`over`) BETWEEN 15 AND 19 THEN 'Death'
    END AS match_phase,
    SUM(total_runs) AS total_runs,
    COUNT(*) AS total_deliveries,
    SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END)
        AS legal_deliveries,
    ROUND(
        SUM(total_runs) * 6.0 /
        NULLIF(
            SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
            0
        ),
        2
    ) AS run_rate
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY match_phase
ORDER BY
    CASE match_phase
        WHEN 'Powerplay' THEN 1
        WHEN 'Middle' THEN 2
        WHEN 'Death' THEN 3
    END;
    
    -- Compare team batting run rates during the Powerplay
SELECT
    batting_team,
    SUM(total_runs) AS total_runs,
    SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END)
        AS legal_deliveries,
    ROUND(
        SUM(total_runs) * 6.0 /
        NULLIF(
            SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
            0
        ),
        2
    ) AS powerplay_run_rate
FROM deliveries
WHERE innings IN (1, 2)
  AND FLOOR(`over`) BETWEEN 0 AND 5
GROUP BY batting_team
ORDER BY powerplay_run_rate DESC;

-- Compare team batting run rates during the middle overs
SELECT
    batting_team,
    SUM(total_runs) AS total_runs,
    SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END)
        AS legal_deliveries,
    ROUND(
        SUM(total_runs) * 6.0 /
        NULLIF(
            SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
            0
        ),
        2
    ) AS middle_overs_run_rate
FROM deliveries
WHERE innings IN (1, 2)
  AND FLOOR(`over`) BETWEEN 6 AND 14
GROUP BY batting_team
ORDER BY middle_overs_run_rate DESC;

-- Compare team batting run rates during the death overs
SELECT
    batting_team,
    SUM(total_runs) AS total_runs,
    SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END)
        AS legal_deliveries,
    ROUND(
        SUM(total_runs) * 6.0 /
        NULLIF(
            SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
            0
        ),
        2
    ) AS death_overs_run_rate
FROM deliveries
WHERE innings IN (1, 2)
  AND FLOOR(`over`) BETWEEN 15 AND 19
GROUP BY batting_team
ORDER BY death_overs_run_rate DESC;
-- Compare bowling economy rates across teams
SELECT
    bowling_team,
    SUM(total_runs) AS runs_conceded,
    SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END)
        AS legal_deliveries,
    ROUND(
        SUM(total_runs) * 6.0 /
        NULLIF(
            SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
            0
        ),
        2
    ) AS bowling_economy
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY bowling_team
ORDER BY bowling_economy ASC;
-- Compare total bowler-credited wickets taken by each team
SELECT
    bowling_team,
    COUNT(*) AS wickets_taken
FROM deliveries
WHERE innings IN (1, 2)
  AND bowler_wicket = 'True'
GROUP BY bowling_team
ORDER BY wickets_taken DESC;

-- Analyze bowling economy and bowler-credited wickets by match phase
SELECT
    CASE
        WHEN FLOOR(`over`) BETWEEN 0 AND 5 THEN 'Powerplay'
        WHEN FLOOR(`over`) BETWEEN 6 AND 14 THEN 'Middle'
        WHEN FLOOR(`over`) BETWEEN 15 AND 19 THEN 'Death'
    END AS match_phase,
    SUM(total_runs) AS runs_conceded,
    SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END)
        AS legal_deliveries,
    ROUND(
        SUM(total_runs) * 6.0 /
        NULLIF(
            SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
            0
        ),
        2
    ) AS bowling_economy,
    SUM(CASE WHEN bowler_wicket = 'True' THEN 1 ELSE 0 END)
        AS wickets_taken
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY match_phase
ORDER BY
    CASE match_phase
        WHEN 'Powerplay' THEN 1
        WHEN 'Middle' THEN 2
        WHEN 'Death' THEN 3
    END;
    -- Compare each team's bowling economy across the three match phases
SELECT
    bowling_team,
    ROUND(
        SUM(CASE WHEN FLOOR(`over`) BETWEEN 0 AND 5
            THEN total_runs ELSE 0 END) * 6.0 /
        NULLIF(SUM(CASE WHEN FLOOR(`over`) BETWEEN 0 AND 5
            AND legal_delivery = 'True' THEN 1 ELSE 0 END), 0),
        2
    ) AS powerplay_economy,
    ROUND(
        SUM(CASE WHEN FLOOR(`over`) BETWEEN 6 AND 14
            THEN total_runs ELSE 0 END) * 6.0 /
        NULLIF(SUM(CASE WHEN FLOOR(`over`) BETWEEN 6 AND 14
            AND legal_delivery = 'True' THEN 1 ELSE 0 END), 0),
        2
    ) AS middle_economy,
    ROUND(
        SUM(CASE WHEN FLOOR(`over`) BETWEEN 15 AND 19
            THEN total_runs ELSE 0 END) * 6.0 /
        NULLIF(SUM(CASE WHEN FLOOR(`over`) BETWEEN 15 AND 19
            AND legal_delivery = 'True' THEN 1 ELSE 0 END), 0),
        2
    ) AS death_economy
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY bowling_team
ORDER BY bowling_team;

-- Rank bowlers by wickets within each match phase
WITH bowler_phase_wickets AS (
    SELECT
        bowler,
        CASE
            WHEN FLOOR(`over`) BETWEEN 0 AND 5 THEN 'Powerplay'
            WHEN FLOOR(`over`) BETWEEN 6 AND 14 THEN 'Middle'
            WHEN FLOOR(`over`) BETWEEN 15 AND 19 THEN 'Death'
        END AS match_phase,
        COUNT(*) AS wickets
    FROM deliveries
    WHERE innings IN (1, 2)
      AND bowler_wicket = 'True'
    GROUP BY bowler, match_phase
),
ranked_bowlers AS (
    SELECT
        bowler,
        match_phase,
        wickets,
        DENSE_RANK() OVER (
            PARTITION BY match_phase
            ORDER BY wickets DESC
        ) AS phase_rank
    FROM bowler_phase_wickets
)
-- Display the top three bowlers in each phase, including ties
SELECT
    bowler,
    match_phase,
    wickets
FROM ranked_bowlers
WHERE phase_rank <= 3
ORDER BY
    CASE match_phase
        WHEN 'Powerplay' THEN 1
        WHEN 'Middle' THEN 2
        WHEN 'Death' THEN 3
    END,
    phase_rank,
    bowler;
    
    -- Calculate total wins and win percentage for each team
SELECT
    team,
    COUNT(*) AS matches_played,
    SUM(won) AS matches_won,
    ROUND(SUM(won) * 100.0 / COUNT(*), 2) AS win_percentage
FROM (
    SELECT
        team1 AS team,
        CASE WHEN match_winner = team1 THEN 1 ELSE 0 END AS won
    FROM matches
    WHERE match_winner IS NOT NULL
      AND match_result NOT IN ('tied')

    UNION ALL

    SELECT
        team2 AS team,
        CASE WHEN match_winner = team2 THEN 1 ELSE 0 END AS won
    FROM matches
    WHERE match_winner IS NOT NULL
      AND match_result NOT IN ('tied')
) AS team_results
GROUP BY team
ORDER BY win_percentage DESC, matches_won DESC;
-- Compare match outcomes based on the toss winner's decision
SELECT
    toss_decision,
    COUNT(*) AS toss_decisions,
    SUM(CASE WHEN toss_winner = match_winner THEN 1 ELSE 0 END)
        AS toss_winner_victories,
    ROUND(
        SUM(CASE WHEN toss_winner = match_winner THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS toss_winner_win_percentage
FROM matches
WHERE toss_winner IS NOT NULL
  AND match_winner IS NOT NULL
  AND match_result <> 'tied'
GROUP BY toss_decision
ORDER BY toss_decision;
-- Compare victories when batting first versus chasing
SELECT
    CASE
        WHEN toss_winner = match_winner
             AND toss_decision = 'Bat' THEN 'Batting first'
        WHEN toss_winner = match_winner
             AND toss_decision = 'Bowl' THEN 'Chasing'
        WHEN toss_winner <> match_winner
             AND toss_decision = 'Bat' THEN 'Chasing'
        WHEN toss_winner <> match_winner
             AND toss_decision = 'Bowl' THEN 'Batting first'
    END AS victory_type,
    COUNT(*) AS matches_won,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM matches
         WHERE match_winner IS NOT NULL
           AND match_result <> 'tied'),
        2
    ) AS win_percentage
FROM matches
WHERE match_winner IS NOT NULL
  AND toss_winner IS NOT NULL
  AND toss_decision IS NOT NULL
  AND match_result <> 'tied'
GROUP BY victory_type
ORDER BY matches_won DESC;
-- Compare batting-first and chasing victories in regular matches only
SELECT
    CASE
        WHEN (toss_decision = 'Bat' AND toss_winner = match_winner)
          OR (toss_decision = 'Bowl' AND toss_winner <> match_winner)
            THEN 'Batting first'
        ELSE 'Chasing'
    END AS victory_type,
    COUNT(*) AS matches_won,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM matches
         WHERE match_winner IS NOT NULL
           AND match_result <> 'tied'
           AND super_over_result = 'False'),
        2
    ) AS win_percentage
FROM matches
WHERE match_winner IS NOT NULL
  AND toss_winner IS NOT NULL
  AND toss_decision IS NOT NULL
  AND match_result <> 'tied'
  AND super_over_result = 'False'
GROUP BY victory_type
ORDER BY matches_won DESC;
-- Count matches hosted at each venue
SELECT
    venue,
    COUNT(*) AS matches_hosted
FROM matches
GROUP BY venue
ORDER BY matches_hosted DESC, venue;
-- Calculate average combined innings runs at each venue
SELECT
    venue,
    COUNT(DISTINCT match_id) AS matches_with_deliveries,
    ROUND(AVG(match_total_runs), 2) AS average_match_runs
FROM (
    SELECT
        match_id,
        venue,
        SUM(total_runs) AS match_total_runs
    FROM deliveries
    WHERE innings IN (1, 2)
    GROUP BY match_id, venue
) AS venue_scores
GROUP BY venue
ORDER BY average_match_runs DESC;
-- Compare batting-first and chasing wins at each venue
SELECT
    venue,
    SUM(CASE WHEN victory_type = 'Batting first' THEN 1 ELSE 0 END)
        AS batting_first_wins,
    SUM(CASE WHEN victory_type = 'Chasing' THEN 1 ELSE 0 END)
        AS chasing_wins,
    COUNT(*) AS decided_matches
FROM (
    SELECT
        venue,
        CASE
            WHEN (toss_decision = 'Bat' AND toss_winner = match_winner)
              OR (toss_decision = 'Bowl' AND toss_winner <> match_winner)
                THEN 'Batting first'
            ELSE 'Chasing'
        END AS victory_type
    FROM matches
    WHERE match_winner IS NOT NULL
      AND toss_winner IS NOT NULL
      AND toss_decision IS NOT NULL
      AND match_result <> 'tied'
      AND super_over_result = 'False'
) AS venue_results
GROUP BY venue
ORDER BY decided_matches DESC, venue;
-- Rank players by their Player of the Match awards
SELECT
    player_of_the_match,
    COUNT(*) AS awards
FROM matches
WHERE player_of_the_match IS NOT NULL
GROUP BY player_of_the_match
ORDER BY awards DESC, player_of_the_match
LIMIT 10;
-- Find the top 10 players by Player of the Match awards
-- Exclude both NULL and empty or whitespace-only values
SELECT
    TRIM(player_of_the_match) AS player,
    COUNT(*) AS awards
FROM matches
WHERE player_of_the_match IS NOT NULL
  AND TRIM(player_of_the_match) <> ''
GROUP BY TRIM(player_of_the_match)
ORDER BY awards DESC, player
LIMIT 10;
-- Display the top 10 run-scorers in IPL 2025
SELECT
    position,
    batsman,
    team,
    matches,
    runs,
    average,
    strike_rate,
    hundreds,
    fifties
FROM orange_cap
ORDER BY runs DESC
LIMIT 10;
-- Display the top 10 wicket-takers in IPL 2025
SELECT
    position,
    bowler,
    team,
    matches,
    wickets,
    economy_rate,
    best_bowling_figure,
    four_wicket_haul,
    five_wicket_haul
FROM purple_cap
ORDER BY wickets DESC
LIMIT 10;
-- Summarize top-15 Orange Cap batter contributions by team
SELECT
    team,
    COUNT(*) AS listed_batters,
    SUM(runs) AS total_runs,
    ROUND(AVG(average), 2) AS average_batting_average,
    ROUND(AVG(strike_rate), 2) AS average_strike_rate
FROM orange_cap
GROUP BY team
ORDER BY total_runs DESC;
-- Summarize top-15 Purple Cap bowler contributions by team
SELECT
    team,
    COUNT(*) AS listed_bowlers,
    SUM(wickets) AS total_wickets,
    ROUND(AVG(economy_rate), 2) AS average_economy_rate,
    MAX(wickets) AS highest_individual_wickets
FROM purple_cap
GROUP BY team
ORDER BY total_wickets DESC;
-- Combine team batting run rate and bowling economy
WITH batting AS (
    SELECT
        batting_team AS team,
        ROUND(
            SUM(total_runs) * 6.0 /
            NULLIF(
                SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
                0
            ),
            2
        ) AS batting_run_rate
    FROM deliveries
    WHERE innings IN (1, 2)
    GROUP BY batting_team
),
bowling AS (
    SELECT
        bowling_team AS team,
        ROUND(
            SUM(total_runs) * 6.0 /
            NULLIF(
                SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END),
                0
            ),
            2
        ) AS bowling_economy
    FROM deliveries
    WHERE innings IN (1, 2)
    GROUP BY bowling_team
)
SELECT
    batting.team,
    batting.batting_run_rate,
    bowling.bowling_economy,
    ROUND(
        batting.batting_run_rate - bowling.bowling_economy,
        2
    ) AS run_rate_difference
FROM batting
JOIN bowling
    ON batting.team = bowling.team
ORDER BY run_rate_difference DESC;
-- Measure variation in team innings scores
SELECT
    batting_team,
    COUNT(*) AS innings_played,
    ROUND(AVG(innings_runs), 2) AS average_innings_score,
    ROUND(STDDEV_POP(innings_runs), 2) AS score_standard_deviation
FROM (
    SELECT
        match_id,
        batting_team,
        innings,
        SUM(total_runs) AS innings_runs
    FROM deliveries
    WHERE innings IN (1, 2)
    GROUP BY match_id, batting_team, innings
) AS innings_scores
GROUP BY batting_team
ORDER BY score_standard_deviation ASC;
-- Identify team innings with fewer than 100 recorded runs
SELECT
    match_id,
    batting_team,
    bowling_team,
    innings,
    SUM(total_runs) AS innings_runs
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY match_id, batting_team, bowling_team, innings
HAVING SUM(total_runs) < 100
ORDER BY innings_runs ASC;
-- Count dismissal types and calculate their share of all dismissals
SELECT
    wicket_type,
    COUNT(*) AS dismissal_count,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM deliveries
         WHERE wicket_type IS NOT NULL
           AND TRIM(wicket_type) <> ''),
        2
    ) AS dismissal_percentage
FROM deliveries
WHERE wicket_type IS NOT NULL
  AND TRIM(wicket_type) <> ''
GROUP BY wicket_type
ORDER BY dismissal_count DESC;
-- Summarize extras conceded by each bowling team
SELECT
    bowling_team,
    SUM(extras) AS total_extras_conceded,
    SUM(wide) AS wides_conceded,
    SUM(noballs) AS noballs_conceded,
    SUM(legbyes) AS legbyes_conceded,
    SUM(byes) AS byes_conceded
FROM deliveries
WHERE innings IN (1, 2)
GROUP BY bowling_team
ORDER BY total_extras_conceded DESC;
-- Compare each team's bowling economy across the three match phases
WITH phase_economy AS (
    SELECT
        bowling_team,
        CASE
            WHEN `over` BETWEEN 0 AND 5 THEN 'Powerplay'
            WHEN `over` BETWEEN 6 AND 14 THEN 'Middle'
            WHEN `over` BETWEEN 15 AND 19 THEN 'Death'
        END AS phase,
        ROUND(
            SUM(total_runs) * 6.0 /
            NULLIF(SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END), 0),
            2
        ) AS economy_rate
    FROM deliveries
    WHERE innings IN (1, 2)
    GROUP BY
        bowling_team,
        CASE
            WHEN `over` BETWEEN 0 AND 5 THEN 'Powerplay'
            WHEN `over` BETWEEN 6 AND 14 THEN 'Middle'
            WHEN `over` BETWEEN 15 AND 19 THEN 'Death'
        END
)
SELECT
    bowling_team,
    MAX(CASE WHEN phase = 'Powerplay' THEN economy_rate END) AS powerplay_economy,
    MAX(CASE WHEN phase = 'Middle' THEN economy_rate END) AS middle_economy,
    MAX(CASE WHEN phase = 'Death' THEN economy_rate END) AS death_economy
FROM phase_economy
GROUP BY bowling_team
ORDER BY bowling_team;
-- Rank bowlers by economy rate within each match phase
WITH bowler_phase AS (
    SELECT
        bowler,
        CASE
            WHEN `over` BETWEEN 0 AND 5 THEN 'Powerplay'
            WHEN `over` BETWEEN 6 AND 14 THEN 'Middle'
            WHEN `over` BETWEEN 15 AND 19 THEN 'Death'
        END AS phase,
        SUM(total_runs) AS runs_conceded,
        SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END) AS legal_balls
    FROM deliveries
    WHERE innings IN (1, 2)
    GROUP BY
        bowler,
        CASE
            WHEN `over` BETWEEN 0 AND 5 THEN 'Powerplay'
            WHEN `over` BETWEEN 6 AND 14 THEN 'Middle'
            WHEN `over` BETWEEN 15 AND 19 THEN 'Death'
        END
),
ranked_bowlers AS (
    SELECT
        bowler,
        phase,
        runs_conceded,
        legal_balls,
        ROUND(runs_conceded * 6.0 / legal_balls, 2) AS economy_rate,
        ROW_NUMBER() OVER (
            PARTITION BY phase
            ORDER BY runs_conceded * 6.0 / legal_balls ASC
        ) AS phase_rank
    FROM bowler_phase
    WHERE legal_balls >= 60
)
SELECT
    bowler,
    phase,
    legal_balls,
    economy_rate
FROM ranked_bowlers
WHERE phase_rank <= 5
ORDER BY phase, phase_rank;
-- Find over values that do not belong to the three defined phases
SELECT
    `over`,
    COUNT(*) AS delivery_count
FROM deliveries
WHERE innings IN (1, 2)
  AND NOT (
      (`over` BETWEEN 0 AND 5)
      OR (`over` BETWEEN 6 AND 14)
      OR (`over` BETWEEN 15 AND 19)
  )
GROUP BY `over`
ORDER BY `over`;
-- Rank bowlers by economy rate using corrected over classification
WITH bowler_phase AS (
    SELECT
        bowler,
        CASE
            WHEN FLOOR(`over`) BETWEEN 0 AND 5 THEN 'Powerplay'
            WHEN FLOOR(`over`) BETWEEN 6 AND 14 THEN 'Middle'
            WHEN FLOOR(`over`) BETWEEN 15 AND 19 THEN 'Death'
        END AS phase,
        SUM(total_runs) AS runs_conceded,
        SUM(CASE WHEN legal_delivery = 'True' THEN 1 ELSE 0 END) AS legal_balls
    FROM deliveries
    WHERE innings IN (1, 2)
    GROUP BY
        bowler,
        CASE
            WHEN FLOOR(`over`) BETWEEN 0 AND 5 THEN 'Powerplay'
            WHEN FLOOR(`over`) BETWEEN 6 AND 14 THEN 'Middle'
            WHEN FLOOR(`over`) BETWEEN 15 AND 19 THEN 'Death'
        END
),
ranked_bowlers AS (
    SELECT
        bowler,
        phase,
        legal_balls,
        ROUND(runs_conceded * 6.0 / legal_balls, 2) AS economy_rate,
        ROW_NUMBER() OVER (
            PARTITION BY phase
            ORDER BY runs_conceded * 6.0 / legal_balls
        ) AS phase_rank
    FROM bowler_phase
    WHERE legal_balls >= 60
)
SELECT
    bowler,
    phase,
    legal_balls,
    economy_rate
FROM ranked_bowlers
WHERE phase_rank <= 5
ORDER BY
    CASE phase
        WHEN 'Powerplay' THEN 1
        WHEN 'Middle' THEN 2
        WHEN 'Death' THEN 3
    END,
    phase_rank;
    -- Find the top 10 batters by strike rate with a minimum of 100 balls faced
SELECT
    striker,
    COUNT(*) AS balls_recorded,
    SUM(runs_of_bat) AS total_runs,
    ROUND(
        SUM(runs_of_bat) * 100.0 / COUNT(*),
        2
    ) AS strike_rate
FROM deliveries
WHERE innings IN (1, 2)
  AND legal_delivery = 'True'
GROUP BY striker
HAVING COUNT(*) >= 100
ORDER BY strike_rate DESC
LIMIT 10;
-- Rank Orange Cap batters by batting average
SELECT
    batsman,
    team,
    matches,
    runs,
    average,
    strike_rate
FROM orange_cap
WHERE runs >= 100
ORDER BY average DESC
LIMIT 10;
-- Identify productive batters using runs, average and strike rate
SELECT
    batsman,
    team,
    runs,
    average,
    strike_rate,
    matches
FROM orange_cap
WHERE runs >= 300
ORDER BY
    average DESC,
    strike_rate DESC;
    -- Compare teams using their batters who scored at least 300 runs
SELECT
    team,
    COUNT(*) AS qualifying_batters,
    SUM(runs) AS combined_runs,
    ROUND(AVG(average), 2) AS average_batting_average,
    ROUND(AVG(strike_rate), 2) AS average_strike_rate
FROM orange_cap
WHERE runs >= 300
GROUP BY team
ORDER BY combined_runs DESC;
-- Rank Purple Cap bowlers by bowling average
SELECT
    bowler,
    team,
    wickets,
    runs,
    ROUND(runs / NULLIF(wickets, 0), 2) AS bowling_average,
    economy_rate
FROM purple_cap
WHERE wickets >= 10
ORDER BY bowling_average ASC
LIMIT 10;
-- Compare wicket-taking volume and bowling efficiency
SELECT
    bowler,
    team,
    wickets,
    ROUND(runs / NULLIF(wickets, 0), 2) AS bowling_average,
    economy_rate,
    four_wicket_haul,
    five_wicket_haul
FROM purple_cap
WHERE wickets >= 15
ORDER BY
    wickets DESC,
    bowling_average ASC;
    -- Analyze the distribution of winning margins
SELECT
    match_result,
    COUNT(*) AS matches_count,
    ROUND(AVG(CAST(wb_runs AS DECIMAL(10,2))), 2) AS average_run_margin,
    ROUND(AVG(CAST(wb_wickets AS DECIMAL(10,2))), 2) AS average_wicket_margin
FROM matches
WHERE match_winner IS NOT NULL
  AND TRIM(match_winner) <> ''
  AND match_result <> 'tied'
GROUP BY match_result
ORDER BY matches_count DESC;
-- Calculate winning margins separately for batting-first and chasing teams
SELECT
    CASE
        WHEN wb_runs IS NOT NULL
             AND TRIM(wb_runs) <> ''
             AND CAST(wb_runs AS DECIMAL(10,2)) > 0
            THEN 'Won by runs'
        WHEN wb_wickets IS NOT NULL
             AND TRIM(wb_wickets) <> ''
             AND CAST(wb_wickets AS DECIMAL(10,2)) > 0
            THEN 'Won by wickets'
        ELSE 'Other or missing margin'
    END AS victory_type,
    COUNT(*) AS matches_count,
    ROUND(AVG(
        CASE
            WHEN CAST(wb_runs AS DECIMAL(10,2)) > 0
            THEN CAST(wb_runs AS DECIMAL(10,2))
        END
    ), 2) AS average_run_margin,
    ROUND(AVG(
        CASE
            WHEN CAST(wb_wickets AS DECIMAL(10,2)) > 0
            THEN CAST(wb_wickets AS DECIMAL(10,2))
        END
    ), 2) AS average_wicket_margin
FROM matches
WHERE match_winner IS NOT NULL
  AND TRIM(match_winner) <> ''
GROUP BY victory_type
ORDER BY matches_count DESC;

-- Find the five largest victories by runs and wickets
(
    SELECT
        match_id,
        match_winner,
        'Won by runs' AS victory_type,
        CAST(wb_runs AS DECIMAL(10,2)) AS winning_margin
    FROM matches
    WHERE wb_runs IS NOT NULL
      AND TRIM(wb_runs) <> ''
      AND CAST(wb_runs AS DECIMAL(10,2)) > 0
    ORDER BY winning_margin DESC
    LIMIT 5
)
UNION ALL
(
    SELECT
        match_id,
        match_winner,
        'Won by wickets' AS victory_type,
        CAST(wb_wickets AS DECIMAL(10,2)) AS winning_margin
    FROM matches
    WHERE wb_wickets IS NOT NULL
      AND TRIM(wb_wickets) <> ''
      AND CAST(wb_wickets AS DECIMAL(10,2)) > 0
    ORDER BY winning_margin DESC
    LIMIT 5
);

-- Compare team success after choosing to bat or bowl at the toss
SELECT
    toss_winner AS team,
    toss_decision,
    COUNT(*) AS toss_wins,
    SUM(
        CASE WHEN toss_winner = match_winner THEN 1 ELSE 0 END
    ) AS matches_won,
    ROUND(
        SUM(CASE WHEN toss_winner = match_winner THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS toss_winner_win_percentage
FROM matches
WHERE toss_winner IS NOT NULL
  AND TRIM(toss_winner) <> ''
  AND match_winner IS NOT NULL
  AND TRIM(match_winner) <> ''
  AND match_result <> 'tied'
GROUP BY toss_winner, toss_decision
ORDER BY team, toss_decision;

-- Final validation of IPL 2025 database tables
SELECT
    'deliveries' AS table_name,
    COUNT(*) AS total_rows
FROM deliveries

UNION ALL

SELECT
    'matches',
    COUNT(*)
FROM matches

UNION ALL

SELECT
    'orange_cap',
    COUNT(*)
FROM orange_cap

UNION ALL

SELECT
    'purple_cap',
    COUNT(*)
FROM purple_cap;