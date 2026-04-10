{{
    config(
        materialized='incremental',
        unique_key='comment_id'
    )
}}

with source as (
    select *
    from read_csv(
        'C:/Users/nikak/OneDrive/Desktop/analytics_pipeline/media_analytics/data/comments.csv',
        header = true,
        ignore_errors = true,
        columns = {
            'row_num': 'BIGINT',
            'Video ID': 'VARCHAR',
            'Comment': 'VARCHAR',
            'Likes': 'DOUBLE',
            'Sentiment': 'DOUBLE'
        }
    )
),

cleaned as (
    select
        "Video ID" || '_' || row_number() over ()   as comment_id,
        "Video ID"                                  as video_id,
        "Comment"                                   as comment_text,
        cast("Likes" as bigint)                     as comment_likes,
        {{ sentiment_label('"Sentiment"') }}         as sentiment

    from source
    where "Comment" is not null
)

select * from cleaned

{% if is_incremental() %}
    where comment_id not in (select comment_id from {{ this }})
{% endif %}