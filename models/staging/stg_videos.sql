{{
    config(
        materialized='incremental',
        unique_key='video_id'
    )
}}

with source as (
    select *
    from read_csv(
        'C:/Users/nikak/OneDrive/Desktop/analytics_pipeline/media_analytics/data/videos-stats.csv',
        header = true,
        ignore_errors = true,
        columns = {
            'row_num': 'BIGINT',
            'Title': 'VARCHAR',
            'Video ID': 'VARCHAR',
            'Published At': 'VARCHAR',
            'Keyword': 'VARCHAR',
            'Likes': 'DOUBLE',
            'Comments': 'DOUBLE',
            'Views': 'DOUBLE'
        }
    )
),

cleaned as (
    select
        "Video ID"                          as video_id,
        "Title"                             as video_title,
        "Keyword"                           as category_name,
        "Published At"                      as publish_date,
        cast("Views" as bigint)             as views,
        cast("Likes" as bigint)             as likes,
        cast("Comments" as bigint)          as comment_count,
        {{ engagement_rate('"Likes"', '"Comments"', '"Views"') }} as engagement_rate_pct,
        row_number() over (
            partition by "Video ID"
            order by "Views" desc
        ) as rn

    from source
    where "Views" > 0
),

deduplicated as (
    select * from cleaned where rn = 1
)

select * from deduplicated

{% if is_incremental() %}
    where video_id not in (select video_id from {{ this }})
{% endif %}