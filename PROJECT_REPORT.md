# IPL 2025 Data Analytics Project Report

## 1. Project Overview

The Indian Premier League (IPL) generates a large amount of data through matches, batting, bowling and ball-by-ball records.

In this project, I analysed IPL 2025 data to understand team performance, player performance, scoring patterns and match results. I used Python for data cleaning and exploratory data analysis, MySQL for querying the data and Power BI to create an interactive dashboard.

The main objective was to turn raw cricket data into useful insights through data analysis and visualisation.

## 2. Project Objectives

The project focused on the following questions:

- Which team performed best during IPL 2025?
- Which teams had better batting and bowling performance?
- Who were the leading run scorers and wicket takers?
- How did scoring patterns change across different match phases?
- What factors and patterns could be observed from match results?
- How did individual teams and players perform in selected matches?

## 3. Dataset Description

The datasets were sourced from Kaggle and included four CSV files.

| Dataset        | Description                | Records |
| -------------- | -------------------------- | ------: |
| matches.csv    | Match details and results  |      74 |
| deliveries.csv | Ball-by-ball match records |  17,183 |
| orange_cap.csv | Top batting performers     |      15 |
| purple_cap.csv | Top bowling performers     |      15 |

The datasets contained information about teams, players, match results, runs, wickets, overs and other match related details.

The Orange Cap and Purple Cap datasets contained the top 15 performers rather than the complete player population.

## 4. Tools and Technologies

| Tool       | Purpose                                |
| ---------- | -------------------------------------- |
| Python     | Data cleaning and exploratory analysis |
| Pandas     | Data manipulation and analysis         |
| NumPy      | Numerical operations                   |
| Matplotlib | Data visualisation                     |
| MySQL      | Data querying and analysis             |
| Power BI   | Interactive dashboard development      |

## 5. Data Cleaning and Preparation

I used Python and Pandas to inspect and prepare the datasets before analysis.

The main preparation work included:

- Checking the structure and dimensions of each dataset.
- Inspecting missing values and data quality.
- Reviewing duplicate records and inconsistent values.
- Preparing cleaned versions of the datasets for analysis.
- Creating a total runs column by combining runs scored from the bat and extras.
- Preparing the data for further analysis in MySQL and Power BI.

The cleaned datasets were used for the subsequent analysis.

## 6. Exploratory Data Analysis

Exploratory Data Analysis helped me understand the overall performance of teams and players.

I explored different areas, including:

**Team Performance**

- Number of matches won by each team.
- Average runs scored per innings.
- Team batting run rates.
- Team bowling economy.

**Batting Performance**

- Total runs scored by players.
- Fours and sixes.
- Batting averages and strike rates.
- Boundary scoring patterns.

**Bowling Performance**

- Wickets taken by bowlers.
- Bowling economy.
- Wicket distribution across match phases.

**Match Analysis**

- Match results and victory margins.
- Scoring patterns across overs.
- Performance in individual matches.

I also examined scoring patterns across the Powerplay, Middle Overs and Death Overs.

## 7. SQL Analysis

I used MySQL to perform structured analysis on the IPL datasets.

The SQL work included:

- Aggregating match and team statistics.
- Analysing team batting and bowling performance.
- Identifying leading run scorers and wicket takers.
- Calculating scoring rates and bowling economy.
- Comparing performance across different match phases.
- Analysing match results and player contributions.

SQL queries helped validate the findings and organise the results for further reporting.

The final SQL script is available in the `SQL` folder.

## 8. Power BI Dashboard

I developed an interactive Power BI report with five pages. Each page focuses on a different area of IPL 2025.

### Page 1: IPL Overview

Provides a summary of the tournament through key performance indicators and team level comparisons.

It includes:

- Total matches, runs, deliveries and dismissals.
- Team performance comparison.
- Distribution of match victories.
- Overall tournament statistics.

### Page 2: Batting Analysis

Focuses on team and individual batting performance.

It includes:

- Runs scored by teams.
- Team batting run rates.
- Fours and sixes analysis.
- Performance across match phases.
- Top batter comparisons.

### Page 3: Bowling Analysis

Provides an overview of team and individual bowling performance.

It includes:

- Team bowling economy.
- Wickets taken by teams.
- Bowling performance across match phases.
- Top wicket takers.
- Bowler economy comparisons.

### Page 4: Season Analysis

Focuses on season results and overall match level patterns.

It includes:

- Match result summaries.
- Matches with and without delivery records.
- Tied matches and Super Over results.
- Analysis of victory types and margins.

### Page 5: Match Analysis

Allows users to select an individual match and explore its performance in more detail.

It includes:

- Team scorecards.
- Runs scored across overs.
- Wickets taken across overs.
- Score progression.
- Top run scorers in the selected match.
- Dismissal types and bowling contributions.

The dashboard includes interactive slicers to explore the available data.

## 9. Key Findings

The analysis produced the following findings:

| Area                                   | Finding                             |
| -------------------------------------- | ----------------------------------- |
| Most team wins                         | Punjab Kings (PBKS) – 11 wins       |
| Highest average runs per innings       | Lucknow Super Giants (LSG) – 194.93 |
| Highest batting run rate               | Sunrisers Hyderabad (SRH) – 10.02   |
| Best team bowling economy              | Mumbai Indians (MI) – 8.88          |
| Most bowler credited wickets by a team | Mumbai Indians (MI) – 109           |
| Highest individual runs                | Sai Sudharsan – 759                 |
| Most individual wickets                | Prasidh Krishna – 25                |

### Scoring Patterns Across Match Phases

The run rates across the three match phases were:

| Match Phase  | Run Rate |
| ------------ | -------: |
| Powerplay    |     9.59 |
| Middle Overs |     9.01 |
| Death Overs  |    10.94 |

The Death Overs had the highest scoring rate, while the Middle Overs had the lowest among the three phases.

### Overall Tournament Statistics

| Metric                  |  Value |
| ----------------------- | -----: |
| Matches                 |     74 |
| Teams                   |     10 |
| Total runs              | 26,371 |
| Batting runs            | 25,196 |
| Deliveries recorded     | 17,183 |
| Legal deliveries        | 16,457 |
| Total dismissals        |    872 |
| Bowler credited wickets |    829 |

## 10. Data Limitations

A few data limitations were identified during the project:

- One match had no corresponding ball-by-ball records.
- Two matches had incomplete delivery records.
- Some differences were observed in extras related records and required careful interpretation.

These limitations are important when interpreting match level and player-level results.

## 11. Project Files

The GitHub repository is organised into the following folders:

| Folder      | Contents                                  |
| ----------- | ----------------------------------------- |
| Python      | Python notebook for data cleaning and EDA |
| SQL         | MySQL analysis queries                    |
| PowerBI     | Interactive Power BI dashboard            |
| Screenshots | Dashboard page previews                   |

The repository also contains the main README file and this detailed project report.

## 12. Conclusion and Learning

This project gave me practical experience in working with a real world sports dataset and using different tools throughout the analytics process.

I worked on data cleaning and exploratory analysis using Python, performed data analysis using MySQL and built an interactive dashboard in Power BI.

It helped me understand how to move from raw data to analysis and finally present the results in a visual and understandable format.

Through this project, I improved my understanding of data preparation, SQL queries, performance analysis, data visualisation and dashboard development.

