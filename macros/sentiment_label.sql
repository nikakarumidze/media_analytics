{#
    Maps the dataset's sentiment score to a label.
    Source encoding: 0 = negative, 1 = neutral, 2 = positive.
    Scores arrive as text such as '2.0', so they go through double first.
    Anything else becomes 'Unknown', which the stg_comments tests reject.
#}

{% macro sentiment_label(column_name) -%}
    case try_cast(try_cast({{ column_name }} as double) as integer)
        when 2 then 'Positive'
        when 1 then 'Neutral'
        when 0 then 'Negative'
        else 'Unknown'
    end
{%- endmacro %}
