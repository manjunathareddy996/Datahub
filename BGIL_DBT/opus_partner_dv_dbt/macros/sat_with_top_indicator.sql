{#- Returns all rows of a satellite plus TOP_INDICATOR: 'Y' for the latest row per pk, else 'N'.
    Latest = highest ldts; ties broken by record_source for a deterministic single 'Y'.
    Use inside a view model so the insert-only satellite is not modified. -#}
{% macro sat_with_top_indicator(sat_model, src_pk, src_ldts='LOAD_DATETIME', src_source='RECORD_SOURCE') %}
select
    s.*,
    case when row_number() over (
            partition by {{ src_pk }}
            order by {{ src_ldts }} desc, {{ src_source }} desc
         ) = 1 then 'Y' else 'N' end as TOP_INDICATOR
from {{ ref(sat_model) }} s
{% endmacro %}

{#- Multi-active satellites: every child row of the latest load group gets 'Y'.
    Group = (src_pk, src_source), matching ma_sat_multi_source change detection. -#}
{% macro ma_sat_with_top_indicator(sat_model, src_pk, src_ldts='LOAD_DATETIME', src_source='RECORD_SOURCE') %}
select
    s.*,
    case when dense_rank() over (
            partition by {{ src_pk }}, {{ src_source }}
            order by {{ src_ldts }} desc
         ) = 1 then 'Y' else 'N' end as TOP_INDICATOR
from {{ ref(sat_model) }} s
{% endmacro %}
