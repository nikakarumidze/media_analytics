with videos as (
    select * from {{ ref('stg_videos') }}
),

comment_sentiment as (
    select
        video_id,
        cast(count_if(sentiment in ('Positive', 'Neutral', 'Negative')) as bigint) as rated_comments,
        cast(count_if(sentiment = 'Positive') as bigint) as positive_comments,
        cast(count_if(sentiment = 'Neutral') as bigint) as neutral_comments,
        cast(count_if(sentiment = 'Negative') as bigint) as negative_comments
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

        -- sentiment counts: the components the rates below are built from,
        -- kept so marts and BI can re-aggregate without averaging rates
        coalesce(c.rated_comments, 0) as rated_comments,
        coalesce(c.positive_comments, 0) as positive_comments,
        coalesce(c.neutral_comments, 0) as neutral_comments,
        coalesce(c.negative_comments, 0) as negative_comments,

        {{ engagement_rate('v.likes', 'v.comment_count', 'v.views') }} as engagement_rate_pct,
        {{ safe_pct('v.likes', 'v.views') }} as like_rate_pct,
        {{ safe_pct('c.positive_comments', 'c.rated_comments') }} as positive_sentiment_pct

    from videos as v
    left join comment_sentiment as c on v.video_id = c.video_id
)

select * from joined
