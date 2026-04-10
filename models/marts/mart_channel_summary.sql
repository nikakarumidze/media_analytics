{{ config(materialized='table') }}

with base as (
    select * from {{ ref('int_video_performance') }}
),

summary as (
    select
        category_name,
        count(distinct video_id)            as total_videos,
        sum(views)                          as total_views,
        sum(likes)                          as total_likes,
        sum(comment_count)                  as total_comments,
        round(avg(engagement_rate_pct), 2)  as avg_engagement_rate,
        round(avg(like_rate_pct), 2)        as avg_like_rate,
        round(avg(positive_sentiment_pct), 2) as avg_positive_sentiment,
        max(views)                          as peak_video_views

    from base
    group by category_name
)

select * from summary
order by total_views desc