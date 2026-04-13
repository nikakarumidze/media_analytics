# 🎬 Media Analytics dbt Project

A data pipeline built with **dbt + DuckDB** that models YouTube video performance data — including views, likes, engagement rates, and comment sentiment — into clean, dashboard-ready tables for client reporting.

Built as a portfolio project demonstrating end-to-end analytics engineering skills: staging, intermediate, and mart layers, incremental loading, reusable macros, data tests, and Power BI visualisation.

---

## 📁 Project Structure

```
media_analytics/
├── data/                          # Raw source CSV files (not committed to git)
│   ├── videos-stats.csv           # YouTube video metrics
│   └── comments.csv               # YouTube comments with sentiment scores
│
├── models/
│   ├── staging/                   # Layer 1: Clean & rename raw data
│   │   ├── stg_videos.sql
│   │   ├── stg_comments.sql
│   │   └── schema.yml
│   │
│   ├── intermediate/              # Layer 2: Business logic & joins
│   │   ├── int_video_performance.sql
│   │   └── schema.yml
│   │
│   └── marts/                     # Layer 3: Dashboard-ready output tables
│       ├── mart_channel_summary.sql
│       ├── mart_top_content.sql
│       └── schema.yml
│
├── macros/                        # Reusable Jinja SQL functions
│   ├── sentiment_label.sql
│   └── engagement_rate.sql
│
├── BI/                            # Power BI project files
│   ├── analysis.Report/           # Report definition (PBIP format)
│   └── analysis.SemanticModel/    # Data model and measures
│
├── dbt_project.yml
└── README.md
```

---

## 🔄 Data Pipeline Lineage

```
data/videos-stats.csv ──► stg_videos ──┐
                                        ├──► int_video_performance ──► mart_channel_summary
data/comments.csv ──────► stg_comments─┘                          └──► mart_top_content
```

---

## 📈 Data Lineage

![dbt Lineage Graph](dbt_lineage.png)

---

## 🧱 Layers Explained

### Staging
Reads raw CSV files, renames columns to snake_case, casts types, and filters invalid rows. No business logic here — just clean, trustworthy source data.

- `stg_videos` — video ID, title, category, views, likes, comment count, engagement rate
- `stg_comments` — comment text, likes, and sentiment label (Positive / Neutral / Negative)

### Intermediate
Joins staging models and applies business logic to produce enriched metrics per video.

- `int_video_performance` — engagement rate, like rate, sentiment breakdown per video

### Marts
Final aggregated tables optimised for BI tools. These are what Power BI connects to.

- `mart_channel_summary` — KPIs per category: total views, avg engagement, avg sentiment
- `mart_top_content` — top 10 videos per category ranked by views

---

## ⚡ Incremental Models

Staging models use **incremental materialisation** so that only new data is processed on each run — avoiding full reloads as the dataset grows.

```sql
{{ config(
    materialized='incremental',
    unique_key='video_id'
) }}

...

{% if is_incremental() %}
    where video_id not in (select video_id from {{ this }})
{% endif %}
```

- First run: loads all rows
- Subsequent runs: only appends rows where `video_id` is not already in the table
- To fully reload from scratch: `dbt run --full-refresh`

---

## 🔧 Reusable Macros (Jinja)

Instead of repeating SQL logic across models, shared calculations are defined once as macros and called anywhere.

### `sentiment_label`
Converts raw numeric sentiment scores into readable labels:

```sql
-- macros/sentiment_label.sql
{% macro sentiment_label(column_name) %}
    case cast({{ column_name }} as integer)
        when 1  then 'Positive'
        when 0  then 'Neutral'
        when -1 then 'Negative'
        else 'Unknown'
    end
{% endmacro %}
```

Usage in a model:
```sql
{{ sentiment_label('"Sentiment"') }} as sentiment
```

### `engagement_rate`
Calculates engagement rate as a percentage of views:

```sql
-- macros/engagement_rate.sql
{% macro engagement_rate(likes, comments, views) %}
    round(
        ({{ likes }} + {{ comments }}) * 100.0 / nullif({{ views }}, 0),
    2)
{% endmacro %}
```

Usage in a model:
```sql
{{ engagement_rate('"Likes"', '"Comments"', '"Views"') }} as engagement_rate_pct
```

---

## ✅ Data Tests

Tests are defined in `schema.yml` files in each layer to ensure data quality.

| Model | Test | Column |
|---|---|---|
| stg_videos | not_null, unique | video_id |
| stg_videos | not_null | views, category_name |
| stg_comments | not_null | video_id |
| stg_comments | accepted_values | sentiment |
| int_video_performance | not_null, unique | video_id |
| int_video_performance | not_null | engagement_rate_pct |
| mart_channel_summary | not_null, unique | category_name |
| mart_top_content | not_null | video_id |

Run all tests:
```bash
dbt test
```

---

## 📊 Power BI Dashboard

The Power BI report connects directly to the DuckDB database via Python and visualises the mart layer. The report is built in **PBIP format** (Power BI Project), which stores each visual as a separate JSON file — making it fully version-controllable in Git.

![Dashboard](dashboard.png)

### Pages

- **Dashboard** — top-level KPIs (total views, likes, comments, peak video, avg engagement), top 10 categories by views, top engagement rates, happiest audiences by sentiment, and top 5 videos
- **Top Content** — KPI cards, donut/pie charts for views and likes share by category, views trend over time, top 10 videos bar chart, and engagement vs views scatter plot
- **Channel Summary** — full category performance breakdown table with KPI cards and bar charts for engagement and likes by category

### DAX Measures

All aggregations are defined as DAX measures in a dedicated `_Measures` table, keeping the data tables clean:

| Measure | Definition |
|---|---|
| Total Views | `SUM(channel_summary[total_views])` |
| Total Likes | `SUM(channel_summary[total_likes])` |
| Total Videos | `SUM(channel_summary[total_videos])` |
| Avg Engagement Rate | `AVERAGE(channel_summary[avg_engagement_rate])` |
| Avg Positive Sentiment | `AVERAGE(channel_summary[avg_positive_sentiment])` |
| Like Rate % | `DIVIDE(total_likes, total_views) * 100` |
| Top Content Total Views | `SUM(top_content[views])` |

### Refreshing Data

```bash
# 1. Run dbt to update mart tables
dbt run

# 2. In Power BI Desktop click Refresh
```

---

## 🚀 Getting Started

### Requirements
- Python 3.12
- dbt-core
- dbt-duckdb

### Setup

```bash
# Create and activate virtual environment
python -m venv analytics_pipeline
analytics_pipeline\Scripts\activate

# Install dependencies
pip install dbt-core dbt-duckdb

# Clone the project
git clone https://github.com/nikakarumidze/media_analytics.git
cd media_analytics

# Add raw data files to data/ folder
# (videos-stats.csv and comments.csv)

# Run the full pipeline
dbt run
dbt test
```

### Commands

```bash
dbt run                  # Run all models
dbt run --full-refresh   # Rebuild all models from scratch
dbt test                 # Run all data quality tests
dbt run --select stg_videos  # Run a single model
dbt docs generate        # Generate documentation
dbt docs serve           # View docs in browser
```

---

## 📦 Data Sources

- **videos-stats.csv** — YouTube video performance metrics (views, likes, comments) per keyword/category
- **comments.csv** — YouTube comments with pre-scored sentiment values (1 = Positive, 0 = Neutral, -1 = Negative)

Source: [Kaggle - YouTube Dataset](https://www.kaggle.com)

---

## 🛠 Tech Stack

| Tool | Purpose |
|---|---|
| dbt-core 1.11 | Data transformation & pipeline orchestration |
| DuckDB | Local analytical database |
| Python 3.12 | Runtime environment |
| Power BI (PBIP) | Dashboard & visualisation |
| Git / GitHub | Version control |
