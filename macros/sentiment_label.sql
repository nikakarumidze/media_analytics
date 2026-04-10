{% macro sentiment_label(column_name) %}
    case cast({{ column_name }} as integer)
        when 1  then 'Positive'
        when 0  then 'Neutral'
        when -1 then 'Negative'
        else 'Unknown'
    end
{% endmacro %}