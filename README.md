# premier-league-etl-project
End-to-end Premier League ETL project using Python, API-Football and SQL Server.

# Premier League Data Analytics Project (2024 Season)

## Project Overview

This project demonstrates an end-to-end football data analytics workflow using Premier League data for the 2024 season.

The project extracts football data from the API-Football API, transforms and cleans it using Python, loads it into Microsoft SQL Server, performs data validation and analysis using SQL, and presents insights through interactive Power BI dashboards.

## Project Objectives

- Extract Premier League standings, fixtures, and team information using an API.
- Clean and transform datasets using Python.
- Load structured data into Microsoft SQL Server.
- Perform data quality checks and validation using SQL.
- Create analytical SQL views for football performance analysis.
- Build interactive dashboards using Power BI.

## Tools and Technologies

- Python
- Jupyter Notebook
- API-Football API
- Pandas
- Requests
- SQLAlchemy
- PyODBC
- Microsoft SQL Server
- SQL
- Power BI

## Project Workflow

### 1. Data Extraction
Retrieved Premier League standings, fixtures, and team details from the API-Football API.

### 2. Data Transformation
Used Python and Pandas to:
- Clean and standardise column names.
- Convert data types.
- Handle duplicate records.
- Calculate total goals and goal difference.

### 3. Data Loading
Loaded the transformed datasets into Microsoft SQL Server.

### 4. Data Validation and SQL Analysis
Performed SQL validation checks for:
- Missing values and duplicates.
- Invalid and inconsistent statistics.
- Relationships between teams, fixtures, and standings.
- Match-level and team-level performance.

Created analytical SQL views for further analysis.

### 5. Power BI Visualisation
Connected the SQL Server data to Power BI and developed interactive dashboards to present football data insights.

## Database Tables

| Table | Description |
|---|---|
| Standings | Premier League team standings and season statistics |
| Fixtures | Match fixtures, scores, and match details |
| Teams | Team information and venue details |

## SQL Views

| View | Purpose |
|---|---|
| MatchDetails_view | Match results and match-level details |
| TeamPerformance_view | Overall team performance and calculated points |
| HomeAwayPerformance_view | Comparison of home and away performance |
| TeamGoalAnalysis_view | Goals scored, conceded, clean sheets, and averages |

## ETL Results

| Dataset | Records |
|---|---:|
| Standings | 20 |
| Fixtures | 380 |
| Teams | 20 |

## Repository Structure

```text
premier-league-etl-project/
│
├── ETL_Project.ipynb
├── football.sql
├── requirements.txt
├── README.md
│
├── power-bi/
│   └── (Power BI report file)
│
└── screenshots/
    └── (Dashboard screenshots)
```

## How to Run the Project

1. Clone this repository.
2. Install the required Python libraries using `pip install -r requirements.txt`.
3. Obtain an API-Football API key.
4. Configure your API key and SQL Server connection.
5. Run the Jupyter Notebook cells in sequence.
6. Execute the SQL script in SQL Server Management Studio after the data has been loaded.
7. Open the Power BI report to explore the dashboards.

**Note:** You need your own API-Football API key and a configured SQL Server database. Do not upload API credentials or sensitive connection details.

## Key Learning Outcomes

- Working with REST APIs.
- Building an ETL pipeline using Python.
- Data cleaning and transformation using Pandas.
- Loading data into SQL Server.
- Writing SQL queries for data validation and analysis.
- Creating analytical SQL views.
- Building interactive dashboards in Power BI.
