{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_GROUP_CENSUS_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__party_group_census, the single source_model of sat_party_group_census_op.
-- HISTORY MODE (dbt run --full-refresh, or --vars '{load_history: true}'): instead of the latest row per key,
-- one stitched row per DISTINCT SOURCE ROW (rows that share the same ldts are all kept). The timeline = every
-- distinct row of every source (row_id = hash of the row). For each timeline row, the source that owns it gives
-- that exact row; every other source gives its latest row with ldts <= the row's ldts (ASOF JOIN). Then the
-- same coalesce_rules apply; load_datetime = the row's ldts. Normal incremental runs keep latest-per-key.
{%- set load_history = flags.FULL_REFRESH or var('load_history', false) -%}
{%- set sources = [
    {
        'model': 'stg_op__azbj_partner_extn',
        'alias': 't0',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'emp_id', 'tgt': 'employee_id', 'cast': None}
        ],
        'source_tag': 'AZBJ_PARTNER_EXTN'
    },
    {
        'model': 'stg_op__bjaz_clm_supp_extn',
        'alias': 't1',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'empcode', 'tgt': 'employee_id', 'cast': None}
        ],
        'source_tag': 'BJAZ_CLM_SUPP_EXTN'
    },
    {
        'model': 'stg_op__bjaz_ctngy_pa_mem_dtls',
        'alias': 't2',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'family_flagging', 'tgt': 'active_indicator', 'cast': None}
        ],
        'source_tag': 'BJAZ_CTNGY_PA_MEM_DTLS'
    },
    {
        'model': 'stg_op__bjaz_ec_mem_dtls_extn',
        'alias': 't3',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member_no', 'tgt': 'member_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_EC_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hcf_member_dtls',
        'alias': 't4',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member_no', 'tgt': 'member_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_HCF_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hlt_ensure_mem_dtls',
        'alias': 't5',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member_no', 'tgt': 'member_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_HLT_ENSURE_MEM_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hm_member_dtls',
        'alias': 't6',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'grade', 'tgt': 'designation_band', 'cast': None},
            {'expr': 'hat_empcode', 'tgt': 'employee_id', 'cast': None},
            {'expr': 'employee_location', 'tgt': 'location_reference', 'cast': None},
            {'expr': 'member_id', 'tgt': 'member_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_pa_detl_extn',
        'alias': 't7',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'ref_no', 'tgt': 'member_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_PA_DETL_EXTN'
    },
    {
        'model': 'stg_op__bjaz_sh_mem_dtls_extn',
        'alias': 't8',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member_no', 'tgt': 'member_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_SH_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_spp_member_dtls',
        'alias': 't9',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member_no', 'tgt': 'member_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_SPP_MEMBER_DTLS'
    }
] -%}
{%- set output_columns = ['active_indicator', 'designation_band', 'employee_id', 'location_reference', 'member_reference'] -%}
{%- set coalesce_rules = {
    'active_indicator': ['t2'],
    'designation_band': ['t6'],
    'employee_id': ['t0', 't1', 't6'],
    'location_reference': ['t6'],
    'member_reference': ['t3', 't4', 't5', 't6', 't7', 't8', 't9']
} %}
with
{%- for src in sources %}
{{ src.alias }}_raw as (
    select
        {{ src.key_expr }} as parent_bk,
        {%- for col in src.columns %}
        {%- if col.cast %}
        nullif(trim(to_varchar({{ col.expr }})), '')::{{ col.cast }} as {{ col.tgt }},
        {%- else %}
        nullif(trim(to_varchar({{ col.expr }})), '') as {{ col.tgt }},
        {%- endif %}
        {%- endfor %}
        {{ src.ldts_column }} as ldts
    from {{ ref(src.model) }}
),
{%- if not load_history %}
{{ src.alias }} as (
    select * from {{ src.alias }}_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
{%- endif %}
{%- endfor %}
{%- if load_history %}
{%- for src in sources %}
{{ src.alias }}_hist as (
    select distinct
        parent_bk,
        {%- for col in src.columns %}
        {{ col.tgt }},
        {%- endfor %}
        ldts,
        hash(parent_bk{% for col in src.columns %}, {{ col.tgt }}{% endfor %}, ldts) as row_id
    from {{ src.alias }}_raw
    where parent_bk is not null and ldts is not null
),
{%- endfor %}
timeline as (
    {%- for src in sources %}
    select parent_bk, ldts as point, '{{ src.alias }}' as tl_owner, row_id as tl_row_id from {{ src.alias }}_hist
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
{%- for src in sources %}
{{ src.alias }} as (
    -- timeline rows owned by this source: that exact source row
    select tl.tl_owner, tl.tl_row_id, s.*
    from timeline tl
    join {{ src.alias }}_hist s on s.row_id = tl.tl_row_id
    where tl.tl_owner = '{{ src.alias }}'
    union all
    -- all other timeline rows: this source's latest row at or before that row's ldts
    select tl.tl_owner, tl.tl_row_id, s.*
    from (select * from timeline where tl_owner <> '{{ src.alias }}') tl
    asof join {{ src.alias }}_hist s
        match_condition (tl.point >= s.ldts)
        on tl.parent_bk = s.parent_bk
),
{%- endfor %}
all_keys as (
    select parent_bk, tl_owner, tl_row_id from timeline
)
{%- else %}
all_keys as (
    {%- for src in sources %}
    select parent_bk from {{ src.alias }}
    {%- if not loop.last %}
    union
    {%- endif %}
    {%- endfor %}
)
{%- endif %}
select
    ak.parent_bk,
    {%- for col in output_columns %}
    {%- if coalesce_rules[col] | length == 1 %}
    {{ coalesce_rules[col][0] }}.{{ col }} as {{ col }},
    {%- else %}
    coalesce({% for a in coalesce_rules[col] %}{{ a }}.{{ col }}{% if not loop.last %}, {% endif %}{% endfor %}) as {{ col }},
    {%- endif %}
    {%- endfor %}
    array_to_string(array_construct_compact(
        {%- for src in sources %}
        case when {{ src.alias }}.parent_bk is not null then '{{ src.source_tag }}' end{% if not loop.last %},{% endif %}
        {%- endfor %}
    ), ', ') as record_source,
    greatest_ignore_nulls({% for src in sources %}{{ src.alias }}.ldts{% if not loop.last %}, {% endif %}{% endfor %}) as load_datetime
from all_keys ak
{%- for src in sources %}
{%- if load_history %}
left join {{ src.alias }} on {{ src.alias }}.tl_owner = ak.tl_owner and {{ src.alias }}.tl_row_id = ak.tl_row_id
{%- else %}
left join {{ src.alias }} on {{ src.alias }}.parent_bk = ak.parent_bk
{%- endif %}
{%- endfor %}
