{{ config(materialized='table') }}

with videos as (
    select * from {{ ref('stg_videos') }}
),

comments as (
    select
        video_id,
        count(*)                                        as total_comments,
        sum(case when sentiment = 'Positive' then 1 else 0 end) as positive_comments,
        sum(case when sentiment = 'Negative' then 1 else 0 end) as negative_comments,
        sum(case when sentiment = 'Neutral'  then 1 else 0 end) as neutral_comments
    from {{ ref('stg_comments') }}
    group by video_id
),

joined as (
    select
        v.video_id,
        v.video_title,
        v.category_name,
        v.publish_date,
        v.views,
        v.likes,
        v.comment_count,

        -- engagement rate
        round((v.likes + v.comment_count) * 100.0 / nullif(v.views, 0), 2)     as engagement_rate_pct,

        -- like rate
        round(v.likes * 100.0 / nullif(v.views, 0), 2)                         as like_rate_pct,

        -- sentiment
        coalesce(c.positive_comments, 0)    as positive_comments,
        coalesce(c.negative_comments, 0)    as negative_comments,
        coalesce(c.neutral_comments, 0)     as neutral_comments,

        round(
            coalesce(c.positive_comments, 0) * 100.0 / nullif(c.total_comments, 0),
        2)                                  as positive_sentiment_pct

    from videos v
    left join comments c on v.video_id = c.video_id
)

select * from joined