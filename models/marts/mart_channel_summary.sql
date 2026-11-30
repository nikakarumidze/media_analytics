-- Grain: one row per category (search keyword).
-- Rates are ratios of sums, not averages of per-video rates, so a category's
-- engagement is weighted by its views. The sums are kept so BI tools can
-- re-aggregate across categories the same way.

with base as (
    select * from {{ ref('int_video_performance') }}
)

select
    category_name,
    cast(count(*) as bigint) as total_videos,
    cast(sum(views) as bigint) as total_views,
    cast(sum(likes) as bigint) as total_likes,
    cast(sum(comment_count) as bigint) as total_comments,
    cast(sum(rated_comments) as bigint) as total_rated_comments,
    cast(sum(positive_comments) as bigint) as total_positive_comments,
    {{ engagement_rate('sum(likes)', 'sum(comment_count)', 'sum(views)') }} as engagement_rate_pct,
    {{ safe_pct('sum(likes)', 'sum(views)') }} as like_rate_pct,
    {{ safe_pct('sum(positive_comments)', 'sum(rated_comments)') }} as positive_sentiment_pct,
    cast(max(views) as bigint) as peak_video_views
from base
group by category_name
