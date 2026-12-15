{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_KYC_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_kyc, the single source_model of sat_party_kyc_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't0',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'ckyc_number', 'tgt': 'ckyc_number', 'cast': None},
            {'expr': 'ckyc_status', 'tgt': 'ckyc_registration_status', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'claim_ckyc_details', 'tgt': 'ckycdetails', 'cast': None},
            {'expr': 'do_you_have_ckyc_number', 'tgt': 'ckycnumberheldindicator', 'cast': None},
            {'expr': 'view_hospital_docs', 'tgt': 'hospitaldocumentsavailableindicator', 'cast': None},
            {'expr': 'kyc_details', 'tgt': 'kycdetail', 'cast': None},
            {'expr': 'kyc_related_details', 'tgt': 'kycrelateddetail', 'cast': None},
            {'expr': 'pop_optional', 'tgt': 'optional_proof_of_possession_type', 'cast': None},
            {'expr': 'pan_aadhaar_linked', 'tgt': 'panaadhaarlinked', 'cast': None},
            {'expr': 'pan_applied_for', 'tgt': 'panappliedindicator', 'cast': None},
            {'expr': 'pan_application_no', 'tgt': 'panappno', 'cast': None},
            {'expr': 'pop_primary', 'tgt': 'primary_proof_of_possession_type', 'cast': None},
            {'expr': 'poa_status', 'tgt': 'proofofaddressstatus', 'cast': None},
            {'expr': 'poi_status', 'tgt': 'proofofidentitystatus', 'cast': None},
            {'expr': 'submission_of_required_documents', 'tgt': 'requireddocumentssubmittedindicator', 'cast': None},
            {'expr': 'service_tax_copy', 'tgt': 'servicetaxcertificatesubmittedindicator', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['ckyc_number', 'ckyc_registration_status', 'ckycdetails', 'ckycnumberheldindicator', 'hospitaldocumentsavailableindicator', 'kycdetail', 'kycrelateddetail', 'optional_proof_of_possession_type', 'panaadhaarlinked', 'panappliedindicator', 'panappno', 'primary_proof_of_possession_type', 'proofofaddressstatus', 'proofofidentitystatus', 'requireddocumentssubmittedindicator', 'servicetaxcertificatesubmittedindicator'] -%}
{%- set coalesce_rules = {
    'ckyc_number': ['t0'],
    'ckyc_registration_status': ['t0'],
    'ckycdetails': ['t1'],
    'ckycnumberheldindicator': ['t1'],
    'hospitaldocumentsavailableindicator': ['t1'],
    'kycdetail': ['t1'],
    'kycrelateddetail': ['t1'],
    'optional_proof_of_possession_type': ['t1'],
    'panaadhaarlinked': ['t1'],
    'panappliedindicator': ['t1'],
    'panappno': ['t1'],
    'primary_proof_of_possession_type': ['t1'],
    'proofofaddressstatus': ['t1'],
    'proofofidentitystatus': ['t1'],
    'requireddocumentssubmittedindicator': ['t1'],
    'servicetaxcertificatesubmittedindicator': ['t1']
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
{{ src.alias }} as (
    select * from {{ src.alias }}_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc{% if src.columns %}, hash({% for col in src.columns %}{{ col.tgt }}{% if not loop.last %}, {% endif %}{% endfor %}) desc{% endif %}) = 1
),
{%- endfor %}
all_keys as (
    {%- for src in sources %}
    select parent_bk from {{ src.alias }}
    {%- if not loop.last %}
    union
    {%- endif %}
    {%- endfor %}
)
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
left join {{ src.alias }} on {{ src.alias }}.parent_bk = ak.parent_bk
{%- endfor %}
