{% macro engagement_rate(likes, comments, views) %}
    round(
        ({{ likes }} + {{ comments }}) * 100.0 / nullif({{ views }}, 0),
    2)
{% endmacro %}