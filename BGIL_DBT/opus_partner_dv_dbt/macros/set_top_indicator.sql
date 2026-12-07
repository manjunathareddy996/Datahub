{#- Stored TOP_INDICATOR on an incremental satellite (Snowflake). Use as a post_hook.
    1. Adds the column if missing.
    2. Finds keys that have a new row (TOP_INDICATOR is null) and re-ranks only those keys.
    3. Sets 'Y' on the latest row and 'N' on older rows (old 'Y' rows are updated to 'N').
    First run / full refresh: every row is null, so every key is computed (self-backfill).

    Single-row sat / sat_multi_source: set_top_indicator(src_pk)
    Multi-active sat:                  set_top_indicator(src_pk, src_cdk=<child key col>, multi_active=true)
      -> 'Y' on all child rows of the latest load per (src_pk, src_source).
    per_source=true: one 'Y' per (src_pk, src_source) instead of one per src_pk (shared OPUS+MAXIMUS sats).
    lob_expr: SQL expression for the LOB, added to the partition so 'Y' is per (src_pk, LOB). LOB is not a column;
      it is the SYSTEM_LOB prefix of RECORD_SOURCE, e.g.
      by_lob=true applies that standard expression. Custom: lob_expr="split_part(RECORD_SOURCE,'_',1) || '_' || split_part(RECORD_SOURCE,'_',2)" -#}
{% macro set_top_indicator(src_pk, src_hashdiff='HASHDIFF', src_ldts='LOAD_DATETIME', src_source='RECORD_SOURCE', src_cdk=none, multi_active=false, per_source=false, lob_expr=none, by_lob=false) %}
{%- if by_lob and not lob_expr -%}
    {%- set lob_expr = "split_part(" ~ src_source ~ ",'_',1) || '_' || split_part(" ~ src_source ~ ",'_',2)" -%}
{%- endif -%}= src_pk ~ (', ' ~ src_source if (multi_active or per_source) else '') ~ (', ' ~ lob_expr if lob_expr else '') -%}
{%- set join_cols = [src_pk, src_ldts, src_hashdiff, src_source] + ([src_cdk] if src_cdk else []) -%}

alter table {{ this }} add column if not exists TOP_INDICATOR varchar(1);

merge into {{ this }} t
using (
    select {{ join_cols | join(', ') }},
        case when {% if multi_active -%}
                  dense_rank() over (partition by {{ grp }} order by {{ src_ldts }} desc)
             {%- else -%}
                  row_number() over (partition by {{ grp }} order by {{ src_ldts }} desc, {{ src_source }} desc)
             {%- endif %} = 1 then 'Y' else 'N' end as NEW_IND
    from {{ this }}
    where ({{ grp }}) in (select {{ grp }} from {{ this }} where TOP_INDICATOR is null)
      and (TOP_INDICATOR is null or TOP_INDICATOR = 'Y')  -- old 'N' rows can never become top, skip them
) r
on {% for c in join_cols %}t.{{ c }} = r.{{ c }}{% if not loop.last %} and {% endif %}{% endfor %}
when matched and (t.TOP_INDICATOR is null or t.TOP_INDICATOR <> r.NEW_IND)
    then update set TOP_INDICATOR = r.NEW_IND

{ 0.000000e+00ndmacro {% endmacro %}
