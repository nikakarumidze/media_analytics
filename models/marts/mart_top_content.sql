{{ config(materialized='table') }}

with base as (
    select * from {{ ref('int_video_performance') }}
),

ranked as (
    select
        *,
        row_number() over (
            partition by category_name
            order by views desc
        ) as rank_in_category
    from base
)

select
    video_id,
    video_title,
    category_name,
    publish_date,
    views,
    likes,
    engagement_rate_pct,
    positive_sentiment_pct,
    rank_in_category

from ranked
where rank_in_category <= 10
order by category_name, rank_in_category