with source as (
    select * from {{ source('youtube', 'comments') }}
),

typed as (
    select
        trim(video_id) as video_id,
        comment as comment_text,
        try_cast(try_cast(likes as double) as bigint) as comment_likes,
        {{ sentiment_label('sentiment') }} as sentiment,
        try_cast(source_row_num as bigint) as source_row_num
    from source
    where
        video_id is not null
        and nullif(trim(comment), '') is not null
),

keyed as (
    select
        *,
        -- Identical comments on the same video (e.g. "first!") are separate
        -- comments, so number them within (video_id, comment_text).
        row_number() over (
            partition by video_id, comment_text
            order by source_row_num
        ) as duplicate_seq
    from typed
)

select
    -- Built from the comment's content, not from row order: the same file
    -- always produces the same keys, whatever order the rows are read in.
    md5(
        video_id || '|' || comment_text || '|' || cast(duplicate_seq as varchar)
    ) as comment_id,
    video_id,
    comment_text,
    comment_likes,
    sentiment
from keyed
