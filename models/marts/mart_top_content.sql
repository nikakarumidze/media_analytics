-- Grain: one row per video, top 10 videos per category by views.
-- Per-video rates are fine to display row by row. To total them in BI, divide
-- the summed components (likes, comment_count, views, ...) instead of
-- averaging the rate columns.

with ranked as (
    select
        *,
        row_number() over (
            partition by category_name
            order by views desc, video_id asc
        ) as rank_in_category
    from {{ ref('int_video_performance') }}
)

select
    video_id,
    video_title,
    category_name,
    publish_date,
    views,
    likes,
    comment_count,
    rated_comments,
    positive_comments,
    engagement_rate_pct,
    positive_sentiment_pct,
    rank_in_category
from ranked
where rank_in_category <= 10
