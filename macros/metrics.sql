{#
    Ratio metrics, defined once and used by every model that needs them.

    They work at any grain: pass row values for a per-video rate, or pass
    sums for a group rate, e.g. engagement_rate('sum(likes)', 'sum(comment_count)', 'sum(views)').
    Never average a rate across rows: that weights a 100-view video the same
    as a 10M-view one. Divide the sums instead.

    Results are unrounded percentages (5.0 = 5%). Rounding is a display concern
    and is left to the BI layer.
#}

{% macro safe_pct(numerator, denominator) -%}
    cast({{ numerator }} as double) * 100 / nullif({{ denominator }}, 0)
{%- endmacro %}

{% macro engagement_rate(likes, comments, views) -%}
    {{ safe_pct('(' ~ likes ~ ') + (' ~ comments ~ ')', views) }}
{%- endmacro %}
