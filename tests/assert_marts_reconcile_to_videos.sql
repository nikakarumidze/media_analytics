-- Every view, like and rated comment in int_video_performance must be counted
-- exactly once in mart_category_summary. A mismatch means a join or filter
-- dropped or duplicated rows. Returns failing rows only.

with source_totals as (
    select
        sum(views) as views,
        sum(likes) as likes,
        sum(rated_comments) as rated_comments
    from {{ ref('int_video_performance') }}
),

mart_totals as (
    select
        sum(total_views) as views,
        sum(total_likes) as likes,
        sum(total_rated_comments) as rated_comments
    from {{ ref('mart_category_summary') }}
)

select
    s.views as source_views,
    m.views as mart_views,
    s.likes as source_likes,
    m.likes as mart_likes,
    s.rated_comments as source_rated_comments,
    m.rated_comments as mart_rated_comments
from source_totals as s
cross join mart_totals as m
where
    s.views is distinct from m.views
    or s.likes is distinct from m.likes
    or s.rated_comments is distinct from m.rated_comments
