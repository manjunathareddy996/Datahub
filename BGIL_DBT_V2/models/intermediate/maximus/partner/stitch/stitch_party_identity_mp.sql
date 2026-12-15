{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_IDENTITY_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_identity, the single source_model of sat_party_identity_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd',
        'alias': 't0',
        'key_expr': 'party_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': '(date_of_birth)::timestamp_ntz', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'first_name', 'tgt': 'first_name', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'last_name', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middle_name', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'nationality', 'tgt': 'nationality', 'cast': None},
            {'expr': 'business_name', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': '(party_start_date)::timestamp_ntz', 'tgt': 'party_origination_date', 'cast': None},
            {'expr': 'party_status', 'tgt': 'party_status', 'cast': None},
            {'expr': 'type_of_party', 'tgt': 'party_type_code', 'cast': None},
            {'expr': 'title', 'tgt': 'salutation', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'country_of_birth', 'tgt': 'country_of_birth', 'cast': None},
            {'expr': 'country_of_residence', 'tgt': 'country_of_residence', 'cast': None},
            {'expr': '(date_of_birth)::timestamp_ntz', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': '(date_of_death)::timestamp_ntz', 'tgt': 'date_of_death', 'cast': None},
            {'expr': 'first_name', 'tgt': 'first_name', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'last_name', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middle_name', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'nationality', 'tgt': 'nationality', 'cast': None},
            {'expr': 'coalesce(bagic_employee_name, beneficiary_name, hospital_name)', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'firms_name', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': '(creation_date)::timestamp_ntz', 'tgt': 'party_origination_date', 'cast': None},
            {'expr': 'status', 'tgt': 'party_status', 'cast': None},
            {'expr': 'partner_type', 'tgt': 'party_sub_type_code', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd',
        'alias': 't2',
        'key_expr': 'party_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': '(party_end_date)::timestamp_ntz', 'tgt': 'partyenddate', 'cast': None},
            {'expr': '(party_last_modification_date)::timestamp_ntz', 'tgt': 'sourcelastmodifieddate', 'cast': None}
        ],
        'source_tag': 'pd'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't3',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'beneficiary_names', 'tgt': 'beneficiarynamelist', 'cast': None},
            {'expr': 'blockunblock_status', 'tgt': 'blockunblockstatus', 'cast': None},
            {'expr': '(claim_applicant_dob)::timestamp_ntz', 'tgt': 'claimapplicantdateofbirth', 'cast': None},
            {'expr': 'claim_applicant_name', 'tgt': 'claimapplicantname', 'cast': None},
            {'expr': 'claim_applicant_name_prefix', 'tgt': 'claimapplicantsalutation', 'cast': None},
            {'expr': 'country_of_citizenship', 'tgt': 'countryofcitizenship', 'cast': None},
            {'expr': 'additional_remarks', 'tgt': 'partyremarks', 'cast': None},
            {'expr': '(effective_date)::timestamp_ntz', 'tgt': 'recordeffectivedate', 'cast': None},
            {'expr': '(end_date)::timestamp_ntz', 'tgt': 'recordenddate', 'cast': None},
            {'expr': 'other_reasons', 'tgt': 'statusreasonotherdetail', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['age', 'country_of_birth', 'country_of_residence', 'date_of_birth', 'date_of_death', 'first_name', 'gender_code', 'last_name', 'middle_name', 'nationality', 'party_full_name', 'party_legal_name', 'party_origination_date', 'party_status', 'party_sub_type_code', 'party_type_code', 'salutation', 'beneficiarynamelist', 'blockunblockstatus', 'claimapplicantdateofbirth', 'claimapplicantname', 'claimapplicantsalutation', 'countryofcitizenship', 'partyenddate', 'partyremarks', 'recordeffectivedate', 'recordenddate', 'sourcelastmodifieddate', 'statusreasonotherdetail'] -%}
{%- set coalesce_rules = {
    'age': ['t1'],
    'country_of_birth': ['t1'],
    'country_of_residence': ['t1'],
    'date_of_birth': ['t0', 't1'],
    'date_of_death': ['t1'],
    'first_name': ['t0', 't1'],
    'gender_code': ['t0', 't1'],
    'last_name': ['t0', 't1'],
    'middle_name': ['t0', 't1'],
    'nationality': ['t0', 't1'],
    'party_full_name': ['t1'],
    'party_legal_name': ['t0', 't1'],
    'party_origination_date': ['t0', 't1'],
    'party_status': ['t0', 't1'],
    'party_sub_type_code': ['t1'],
    'party_type_code': ['t0'],
    'salutation': ['t0'],
    'beneficiarynamelist': ['t3'],
    'blockunblockstatus': ['t3'],
    'claimapplicantdateofbirth': ['t3'],
    'claimapplicantname': ['t3'],
    'claimapplicantsalutation': ['t3'],
    'countryofcitizenship': ['t3'],
    'partyenddate': ['t2'],
    'partyremarks': ['t3'],
    'recordeffectivedate': ['t3'],
    'recordenddate': ['t3'],
    'sourcelastmodifieddate': ['t2'],
    'statusreasonotherdetail': ['t3']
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
