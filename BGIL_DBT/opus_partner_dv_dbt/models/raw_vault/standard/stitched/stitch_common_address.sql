{{ config(materialized='view') }}

-- Incremental stitch for SAT_COMMON_ADDRESS (HUB_LOCATION grain).
-- 5 code_branch sources using the stitch_incremental macro.
-- ADDRESS_VARIANT ('<TABLE> : <address columns>'): built here in the stitch model, around the
-- unchanged stitch_incremental output. Each source below carries variant_table (+ optional
-- variant_columns; default = all its mapped source columns). Variants of every table that holds
-- the same parent_bk are joined with ' ; '. BJAZ_PINCODE lists its columns explicitly because
-- 'status' is mapped to postal_code but is not an address value.
-- Composite-branch sources (content-hash keyed) are excluded from this macro-driven pattern.

{%- set sources = [
    {
        'model': 'stg_partner__azbj_address_extn',
        'alias': 't0',
        'key_column': 'add_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'address_line6', 'tgt': 'address_line_2'},
            {'src': 'address_line7', 'tgt': 'address_line_3'},
            {'src': 'building_name', 'tgt': 'building_name'},
            {'src': 'residence_country', 'tgt': 'country_name'},
            {'src': 'door_no', 'tgt': 'door_number'},
            {'src': 'plot_street_no', 'tgt': 'street_name'}
        ],
        'variant_table': 'AZBJ_ADDRESS_EXTN',
        'source_tag': 'OPUS_PARTNER_AZBJ_ADDRESS_EXTN'
    },
    {
        'model': 'stg_partner__bjaz_clm_supp_extn',
        'alias': 't1',
        'key_column': 'billing_loc',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'parent_co_add_line1', 'tgt': 'address_line_1'},
            {'src': 'parent_co_add_line2', 'tgt': 'address_line_2'},
            {'src': 'parent_co_add_line3', 'tgt': 'address_line_3'},
            {'src': 'country_code', 'tgt': 'country_code'},
            {'src': 'country', 'tgt': 'country_name'},
            {'src': 'billing_state', 'tgt': 'state_name'}
        ],
        'variant_table': 'BJAZ_CLM_SUPP_EXTN',
        'source_tag': 'OPUS_PARTNER_BJAZ_CLM_SUPP_EXTN'
    },
    {
        'model': 'stg_partner__bjaz_pincode',
        'alias': 't3',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'city', 'tgt': 'city'},
            {'src': 'status', 'tgt': 'postal_code'},
            {'src': 'state', 'tgt': 'state_name'}
        ],
        'variant_table': 'BJAZ_PINCODE',
        'variant_columns': ['city', 'state', 'pincode'],
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE'
    },
    {
        'model': 'stg_partner__bjaz_pincode_master',
        'alias': 't4',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'city', 'tgt': 'city'},
            {'src': 'state', 'tgt': 'state_name'}
        ],
        'variant_table': 'BJAZ_PINCODE_MASTER',
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE_MASTER'
    },
    {
        'model': 'stg_partner__cp_addresses',
        'alias': 't5',
        'key_column': 'add_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'address_line1', 'tgt': 'address_line_1'},
            {'src': 'address_line2', 'tgt': 'address_line_2'},
            {'src': 'address_line3', 'tgt': 'address_line_3'},
            {'src': 'country_code', 'tgt': 'country_code'},
            {'src': 'postcode', 'tgt': 'postal_code'}
        ],
        'variant_table': 'CP_ADDRESSES',
        'source_tag': 'OPUS_PARTNER_CP_ADDRESSES'
    }
] -%}

{%- set output_columns = ['address_line_1', 'address_line_2', 'address_line_3', 'building_name', 'city', 'country_code', 'country_name', 'door_number', 'postal_code', 'state_name', 'street_name'] -%}

{%- set coalesce_rules = {
    'address_line_1': ['t1', 't5'],
    'address_line_2': ['t0', 't1', 't5'],
    'address_line_3': ['t0', 't1', 't5'],
    'building_name': ['t0'],
    'city': ['t3', 't4'],
    'country_code': ['t1', 't5'],
    'country_name': ['t0', 't1'],
    'door_number': ['t0'],
    'postal_code': ['t3', 't5'],
    'state_name': ['t1', 't3', 't4'],
    'street_name': ['t0']
} %}

WITH stitched AS (
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_common_address'
) }}
),
variants AS (
{%- for src in sources %}
    {%- set vcols = src.variant_columns if src.variant_columns else src.columns | map(attribute='src') | list %}
    SELECT
        {{ src.key_column }} AS parent_bk,
        CASE WHEN ARRAY_SIZE(ARRAY_CONSTRUCT_COMPACT(
                {%- for vc in vcols %}
                NULLIF(TRIM(TO_VARCHAR({{ vc }})), ''){% if not loop.last %},{% endif %}
                {%- endfor %})) > 0
             THEN UPPER('{{ src.variant_table }} : ' || ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(
                {%- for vc in vcols %}
                NULLIF(TRIM(TO_VARCHAR({{ vc }})), ''){% if not loop.last %},{% endif %}
                {%- endfor %}), ' '))
        END AS address_variant
    FROM {{ this.database }}.{{ this.schema }}.{{ src.model }}
    WHERE {{ src.key_column }} IN (SELECT parent_bk FROM stitched)
    {% if not loop.last %}UNION ALL{% endif %}
{%- endfor %}
),
variant_agg AS (
    SELECT parent_bk,
           LISTAGG(DISTINCT address_variant, ' ; ') WITHIN GROUP (ORDER BY address_variant) AS address_variant
    FROM variants
    WHERE address_variant IS NOT NULL
    GROUP BY parent_bk
)
SELECT s.*, v.address_variant
FROM stitched s
LEFT JOIN variant_agg v ON v.parent_bk = s.parent_bk
