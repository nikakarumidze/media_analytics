with source as (
    select * from {{ source('youtube', 'videos_stats') }}
),

typed as (
    select
        trim(video_id) as video_id,
        title as video_title,
        keyword as category_name,
        try_cast(published_at as date) as publish_date,
        try_cast(try_cast(views as double) as bigint) as views,
        try_cast(try_cast(likes as double) as bigint) as likes,
        try_cast(try_cast(comments as double) as bigint) as comment_count,
        try_cast(source_row_num as bigint) as source_row_num
    from source
    where video_id is not null
),

deduplicated as (
    -- A video found by two search keywords appears twice with identical stats.
    -- Keep one row per video. The tie-breakers make the choice of category
    -- deterministic: without them, equal view counts pick an arbitrary row.
    select *
    from typed
    where views > 0
    qualify row_number() over (
        partition by video_id
        order by views desc, likes desc, category_name asc, source_row_num asc
    ) = 1
)

select
    video_id,
    video_title,
    category_name,
    publish_date,
    views,
    likes,
    comment_count
from deduplicated
