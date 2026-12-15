{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_IDENTITY_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_identity, the single source_model of sat_party_identity_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'enter_dob', 'tgt': 'date_of_birth', 'cast': 'timestamp_ntz'},
            {'expr': 'coalesce(insured_name, member_name, sub_imd_name)', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmpty',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(partycode),'') is not null then nullif(trim(partycode), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'firstname', 'tgt': 'first_name', 'cast': None},
            {'expr': 'lastname', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middlename', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'business_name', 'tgt': 'party_legal_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PARTY'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_party',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(partycode),'') is not null then nullif(trim(partycode), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'firstname', 'tgt': 'first_name', 'cast': None},
            {'expr': 'lastname', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middlename', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'business_name', 'tgt': 'party_legal_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_PARTY'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(party_name_code),'') is not null then nullif(trim(party_name_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'party_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv',
        'alias': 't4',
        'key_expr': "nullif(trim(case when nullif(trim(hospital_id),'') is not null then 'PROVIDER:' || nullif(trim(hospital_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'hospital_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr',
        'alias': 't5',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': 'timestamp_ntz'},
            {'expr': 'first_name', 'tgt': 'first_name', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'last_name', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middle_name', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'nationality', 'tgt': 'nationality', 'cast': None},
            {'expr': 'business_name', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': 'party_status', 'tgt': 'party_status', 'cast': None},
            {'expr': 'type_of_party', 'tgt': 'party_type_code', 'cast': None},
            {'expr': 'title', 'tgt': 'salutation', 'cast': None},
            {'expr': 'created_by', 'tgt': 'created_by_user_reference', 'cast': None},
            {'expr': 'party_last_modification_date', 'tgt': 'record_last_modified_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't6',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'country_of_birth', 'tgt': 'country_of_birth', 'cast': None},
            {'expr': 'country_of_residence', 'tgt': 'country_of_residence', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': 'timestamp_ntz'},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'country_of_citizenship', 'tgt': 'nationality', 'cast': None},
            {'expr': 'coalesce(company, legal_name_of_business)', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': 'country', 'tgt': 'party_country', 'cast': None},
            {'expr': 'reference_code', 'tgt': 'source_reference_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_msp_msd_prop_pv',
        'alias': 't7',
        'key_expr': "nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'nominee_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't8',
        'key_expr': "nullif(trim(case when nullif(trim(w2_policy_holder_code),'') is not null then nullif(trim(w2_policy_holder_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'type_of_client', 'tgt': 'party_type_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_policy_relation',
        'alias': 't9',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'party_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_RELATION'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp',
        'alias': 't10',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': 'timestamp_ntz'},
            {'expr': 'first_name', 'tgt': 'first_name', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'last_name', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middle_name', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'nationality', 'tgt': 'nationality', 'cast': None},
            {'expr': 'business_name', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': 'party_status', 'tgt': 'party_status', 'cast': None},
            {'expr': 'type_of_party', 'tgt': 'party_type_code', 'cast': None},
            {'expr': 'title', 'tgt': 'salutation', 'cast': None},
            {'expr': 'created_by', 'tgt': 'created_by_user_reference', 'cast': None},
            {'expr': 'party_last_modification_date', 'tgt': 'record_last_modified_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't11',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'country_of_birth', 'tgt': 'country_of_birth', 'cast': None},
            {'expr': 'country_of_residence', 'tgt': 'country_of_residence', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': 'timestamp_ntz'},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'country_of_citizenship', 'tgt': 'nationality', 'cast': None},
            {'expr': 'bagic_employee_name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'coalesce(company, legal_name_of_business)', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': 'type_of_insured', 'tgt': 'party_sub_type_code', 'cast': None},
            {'expr': 'policy_holder_type', 'tgt': 'party_type_code', 'cast': None},
            {'expr': 'country', 'tgt': 'party_country', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_msp_imsd_inp_pv',
        'alias': 't12',
        'key_expr': "nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'nominee_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't13',
        'key_expr': "nullif(trim(case when nullif(trim(w2_policy_holder_code),'') is not null then nullif(trim(w2_policy_holder_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'type_of_client', 'tgt': 'party_type_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't14',
        'key_expr': "nullif(trim(case when nullif(trim(claimant_party_code),'') is not null then nullif(trim(claimant_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'guardian_name', 'tgt': 'guardian_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['age', 'country_of_birth', 'country_of_residence', 'date_of_birth', 'first_name', 'gender_code', 'last_name', 'middle_name', 'nationality', 'party_full_name', 'party_legal_name', 'party_status', 'party_sub_type_code', 'party_type_code', 'salutation', 'created_by_user_reference', 'guardian_name', 'party_country', 'record_last_modified_date', 'source_reference_code'] -%}
{%- set coalesce_rules = {
    'age': ['t6', 't11'],
    'country_of_birth': ['t6', 't11'],
    'country_of_residence': ['t6', 't11'],
    'date_of_birth': ['t0', 't5', 't6', 't10', 't11'],
    'first_name': ['t1', 't2', 't5', 't10'],
    'gender_code': ['t5', 't6', 't10', 't11'],
    'last_name': ['t1', 't2', 't5', 't10'],
    'middle_name': ['t1', 't2', 't5', 't10'],
    'nationality': ['t5', 't6', 't10', 't11'],
    'party_full_name': ['t0', 't3', 't4', 't7', 't9', 't11', 't12'],
    'party_legal_name': ['t1', 't2', 't5', 't6', 't10', 't11'],
    'party_status': ['t5', 't10'],
    'party_sub_type_code': ['t11'],
    'party_type_code': ['t5', 't8', 't10', 't11', 't13'],
    'salutation': ['t5', 't10'],
    'created_by_user_reference': ['t5', 't10'],
    'guardian_name': ['t14'],
    'party_country': ['t6', 't11'],
    'record_last_modified_date': ['t5', 't10'],
    'source_reference_code': ['t6']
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
