{{ config(materialized='view') }}

-- INTERMEDIATE STITCH for AUG_CLAIM_APPROVAL_ACTION_MT (Maximus Travel)
-- Grain: CLAIM
--
-- For multiple records with the same parent_bk:
-- Select the latest NON-NULL value independently for each column.
--
-- Source priority:
-- ACTION_CLOSURE_DATE       : t0
-- ACTION_REMARKS            : t0, then t1
-- LAST_UPDATED_BY_REFERENCE : t0
--
-- RECORD_SOURCE contains contributing source table names.
-- LOAD_DATETIME is the maximum source REC_REFRESH_AT.

{%- set sources = [
    {
        'model': 'stg_mt__clm_clmd_clma_msp_msd_prop_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(foreign_key),'') is not null then nullif(trim(foreign_key), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {
                'expr': 'closure_date',
                'tgt': 'action_closure_date',
                'cast': 'timestamp_ntz'
            },
            {
                'expr': 'remarks',
                'tgt': 'action_remarks',
                'cast': None
            },
            {
                'expr': 'last_updated_by',
                'tgt': 'last_updated_by_reference',
                'cast': None
            }
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(foreign_key),'') is not null then nullif(trim(foreign_key), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {
                'expr': 'remarks',
                'tgt': 'action_remarks',
                'cast': None
            }
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    }
] -%}

{%- set output_columns = [
    'action_closure_date',
    'action_remarks',
    'last_updated_by_reference'
] -%}

{%- set coalesce_rules = {
    'action_closure_date': ['t0'],
    'action_remarks': ['t0', 't1'],
    'last_updated_by_reference': ['t0']
} %}

WITH

{%- for src in sources %}

-- Step 1: Read and normalize source columns.
{{ src.alias }}_raw AS (

    SELECT

        {{ src.key_expr }} AS parent_bk,

        {%- for col in src.columns %}

        {%- if col.cast %}

        NULLIF(
            TRIM(TO_VARCHAR({{ col.expr }})),
            ''
        )::{{ col.cast }} AS {{ col.tgt }},

        {%- else %}

        NULLIF(
            TRIM(TO_VARCHAR({{ col.expr }})),
            ''
        ) AS {{ col.tgt }},

        {%- endif %}

        {%- endfor %}

        {{ src.ldts_column }} AS ldts

    FROM {{ ref(src.model) }}

),

-- Step 2: Fill each column using the latest non-NULL value
-- available for the same parent_bk.
{{ src.alias }}_filled AS (

    SELECT

        parent_bk,

        {%- for col in src.columns %}

        FIRST_VALUE({{ col.tgt }}) IGNORE NULLS OVER (

            PARTITION BY parent_bk

            ORDER BY ldts DESC NULLS LAST

            ROWS BETWEEN
                UNBOUNDED PRECEDING
                AND UNBOUNDED FOLLOWING

        ) AS {{ col.tgt }},

        {%- endfor %}

        ldts

    FROM {{ src.alias }}_raw

    WHERE parent_bk IS NOT NULL

),

-- Step 3: Retain one row per parent_bk.
{{ src.alias }} AS (

    SELECT *

    FROM {{ src.alias }}_filled

    QUALIFY ROW_NUMBER() OVER (

        PARTITION BY parent_bk

        ORDER BY ldts DESC NULLS LAST

    ) = 1

),

{%- endfor %}

-- Step 4: Collect all distinct claim keys.
all_keys AS (

    {%- for src in sources %}

    SELECT parent_bk
    FROM {{ src.alias }}

    {%- if not loop.last %}

    UNION

    {%- endif %}

    {%- endfor %}

)

-- Step 5: Stitch sources using configured priorities.
SELECT

    ak.parent_bk,

    {%- for col in output_columns %}

    {%- if coalesce_rules[col] | length == 1 %}

    {{ coalesce_rules[col][0] }}.{{ col }}
        AS {{ col }},

    {%- else %}

    COALESCE(

        {%- for a in coalesce_rules[col] %}

        {{ a }}.{{ col }}

        {%- if not loop.last %}, {% endif %}

        {%- endfor %}

    ) AS {{ col }},

    {%- endif %}

    {%- endfor %}

    ARRAY_TO_STRING(

        ARRAY_CONSTRUCT_COMPACT(

            {%- for src in sources %}

            CASE
                WHEN {{ src.alias }}.parent_bk IS NOT NULL
                THEN '{{ src.source_tag }}'
            END

            {%- if not loop.last %}, {% endif %}

            {%- endfor %}

        ),

        ', '

    ) AS record_source,

    GREATEST_IGNORE_NULLS(

        {%- for src in sources %}

        {{ src.alias }}.ldts

        {%- if not loop.last %}, {% endif %}

        {%- endfor %}

    ) AS load_datetime

FROM all_keys ak

{%- for src in sources %}

LEFT JOIN {{ src.alias }}

    ON {{ src.alias }}.parent_bk = ak.parent_bk

{%- endfor %}