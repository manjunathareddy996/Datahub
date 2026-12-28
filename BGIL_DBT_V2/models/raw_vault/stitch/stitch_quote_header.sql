{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_QUOTE_HEADER, QUOTE grain, one row per QUOTE_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per QUOTE_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_quote_header_opus_trv
--       MAXIMUS = sat_quote_header_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. QUOTE_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = [
    'ACTION_REASON_TEXT',
    'BANCASSURANCE_SOURCED_INDICATOR',
    'BILLING_STAKE_CODE',
    'BUSINESS_EVENT_TYPE',
    'BUSINESS_TYPE_CODE',
    'CANCELLED_BY_USER_REFERENCE',
    'CBM_REFERENCE_NUMBER',
    'CREATED_BY_USER_REFERENCE',
    'EFFECTIVE_DATE',
    'EMAIL_COMMUNICATION_REFERENCE',
    'EMPLOYER_ORGANISATION_NAME',
    'ENDORSEMENT_INVOICE_REFERENCE',
    'ENDORSEMENT_TYPE',
    'ENDORSEMENT_TYPE_CODE',
    'ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE',
    'EXPIRING_POLICY_INSURER_NAME',
    'EXTERNAL_REFERENCE_DETAILS',
    'EXTERNAL_REFERENCE_IDENTIFIER',
    'FIRST_YEAR_INDICATOR',
    'GLOBAL_ACCOUNT_INDICATOR',
    'GROUP_NAME',
    'GROUP_TYPE',
    'INSURED_EMPLOYEE_CODE',
    'INTIMATION_DATE',
    'LEAD_REFERENCE',
    'OPERATING_UNIT_CODE',
    'POLICY_REFERENCE_NUMBER',
    'POLICY_UNIQUE_IDENTIFICATION_CODE',
    'PREMIUM_CALCULATOR_URN',
    'PREMIUM_PAYER_REFERENCE',
    'PREMIUM_PAYMENT_MODE',
    'PREMIUM_PAYMENT_OPTION',
    'PREMIUM_TRANSACTION_REFERENCE_NUMBER',
    'PROGRAMME_IDENTIFIER',
    'PROSPECT_REFERENCE',
    'QUOTED_PLAN_CODE',
    'QUOTED_POLICY_SUB_STATUS',
    'QUOTED_POLICY_TYPE',
    'QUOTE_CAPTURE_EVENT_CODE',
    'QUOTE_DATE',
    'QUOTE_REMARKS',
    'QUOTE_SOURCE',
    'QUOTE_STATUS',
    'RECORD_ENTRY_DATE',
    'REFERRAL_INDICATOR',
    'REINSURANCE_PLACEMENT_PENDING_INDICATOR',
    'RENEWAL_APPLICABLE_INDICATOR',
    'RENEWAL_NOTICE_EXCEPTION_CLUSTER_NAME',
    'RENEWAL_QUOTE_GENERATED_INDICATOR',
    'REPLACED_POLICY_EXPIRY_DATE',
    'REPLACED_POLICY_INCEPTION_DATE',
    'REPLACED_POLICY_PRODUCT_CODE',
    'REQUESTED_COVER_END_DATE',
    'REQUESTED_COVER_END_TIME',
    'REQUESTED_COVER_START_DATE',
    'REQUESTED_COVER_START_TIME',
    'REQUESTED_POLICY_TERM',
    'REQUESTED_POLICY_TERM_UNIT',
    'REQUESTED_SUM_INSURED',
    'REQUESTED_SUM_INSURED_IN_BASE_CURRENCY',
    'REQUESTED_SUM_INSURED_IN_SUM_INSURED_CURRENCY',
    'REQUESTED_SUM_INSURED_IN_TRANSACTION_CURRENCY',
    'SERVICING_ACTION_REASON',
    'SOURCE_OF_BUSINESS_CODE',
    'SOURCE_POLICY_IDENTIFIER',
    'SOURCE_RECORD_IDENTIFIER',
    'SOURCE_SYSTEM_CONTRACT_IDENTIFIER',
    'SOURCE_SYSTEM_ENDORSEMENT_NUMBER',
    'SUM_INSURED_CURRENCY_CODE',
    'SUM_INSURED_CURRENCY_EXCHANGE_RATE',
    'TOUR_TYPE_CODE',
    'TRANSIT_JOURNEY_COVER',
    'UNDERWRITING_REFERRAL_REQUIRED_INDICATOR'
] -%}
{%- set ts_columns = ['EFFECTIVE_DATE', 'INTIMATION_DATE', 'RECORD_ENTRY_DATE', 'REPLACED_POLICY_EXPIRY_DATE', 'REPLACED_POLICY_INCEPTION_DATE', 'REQUESTED_COVER_END_DATE'] -%}
{%- set date_columns = [] -%}
{%- set sources = [
    {'model': 'sat_quote_header_opus_trv', 'system': 'OPUS', 'columns': ['QUOTE_DATE']},
    {'model': 'sat_quote_header_maxi_trv', 'system': 'MAXIMUS', 'columns': ['LEAD_REFERENCE', 'PROSPECT_REFERENCE', 'QUOTE_REMARKS', 'QUOTE_SOURCE', 'QUOTE_STATUS', 'REQUESTED_COVER_START_DATE', 'REQUESTED_POLICY_TERM', 'REQUESTED_SUM_INSURED', 'ACTION_REASON_TEXT', 'BANCASSURANCE_SOURCED_INDICATOR', 'BILLING_STAKE_CODE', 'BUSINESS_EVENT_TYPE', 'BUSINESS_TYPE_CODE', 'CANCELLED_BY_USER_REFERENCE', 'CBM_REFERENCE_NUMBER', 'CREATED_BY_USER_REFERENCE', 'EFFECTIVE_DATE', 'EMAIL_COMMUNICATION_REFERENCE', 'EMPLOYER_ORGANISATION_NAME', 'ENDORSEMENT_INVOICE_REFERENCE', 'ENDORSEMENT_TYPE', 'ENDORSEMENT_TYPE_CODE', 'ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE', 'EXPIRING_POLICY_INSURER_NAME', 'EXTERNAL_REFERENCE_DETAILS', 'EXTERNAL_REFERENCE_IDENTIFIER', 'FIRST_YEAR_INDICATOR', 'GLOBAL_ACCOUNT_INDICATOR', 'GROUP_NAME', 'GROUP_TYPE', 'INSURED_EMPLOYEE_CODE', 'INTIMATION_DATE', 'OPERATING_UNIT_CODE', 'POLICY_REFERENCE_NUMBER', 'POLICY_UNIQUE_IDENTIFICATION_CODE', 'PREMIUM_CALCULATOR_URN', 'PREMIUM_PAYER_REFERENCE', 'PREMIUM_PAYMENT_MODE', 'PREMIUM_PAYMENT_OPTION', 'PREMIUM_TRANSACTION_REFERENCE_NUMBER', 'PROGRAMME_IDENTIFIER', 'QUOTED_PLAN_CODE', 'QUOTED_POLICY_SUB_STATUS', 'QUOTED_POLICY_TYPE', 'QUOTE_CAPTURE_EVENT_CODE', 'RECORD_ENTRY_DATE', 'REFERRAL_INDICATOR', 'REINSURANCE_PLACEMENT_PENDING_INDICATOR', 'RENEWAL_APPLICABLE_INDICATOR', 'RENEWAL_NOTICE_EXCEPTION_CLUSTER_NAME', 'RENEWAL_QUOTE_GENERATED_INDICATOR', 'REPLACED_POLICY_EXPIRY_DATE', 'REPLACED_POLICY_INCEPTION_DATE', 'REPLACED_POLICY_PRODUCT_CODE', 'REQUESTED_COVER_END_DATE', 'REQUESTED_COVER_END_TIME', 'REQUESTED_COVER_START_TIME', 'REQUESTED_POLICY_TERM_UNIT', 'REQUESTED_SUM_INSURED_IN_BASE_CURRENCY', 'REQUESTED_SUM_INSURED_IN_SUM_INSURED_CURRENCY', 'REQUESTED_SUM_INSURED_IN_TRANSACTION_CURRENCY', 'SERVICING_ACTION_REASON', 'SOURCE_OF_BUSINESS_CODE', 'SOURCE_POLICY_IDENTIFIER', 'SOURCE_RECORD_IDENTIFIER', 'SOURCE_SYSTEM_CONTRACT_IDENTIFIER', 'SOURCE_SYSTEM_ENDORSEMENT_NUMBER', 'SUM_INSURED_CURRENCY_CODE', 'SUM_INSURED_CURRENCY_EXCHANGE_RATE', 'TOUR_TYPE_CODE', 'TRANSIT_JOURNEY_COVER', 'UNDERWRITING_REFERRAL_REQUIRED_INDICATOR']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        QUOTE_HKEY,
        '{{ s.system }}' as SOURCE_SYSTEM,
        {%- for c in payload %}
        {%- if c in s.columns %}
        {{ c }},
        {%- else %}
        cast(null as varchar) as {{ c }},
        {%- endif %}
        {%- endfor %}
        LOAD_DATETIME,
        {{ loop.index }} as SOURCE_RANK
    from {{ ref(s.model) }}
    qualify row_number() over (partition by QUOTE_HKEY order by LOAD_DATETIME desc) = 1
),
{%- endfor %}
unioned as (
    {%- for s in sources %}
    select * from src_{{ loop.index }}
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
stitched as (
    select
        QUOTE_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by QUOTE_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by QUOTE_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by QUOTE_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['QUOTE_HKEY', 'SOURCE_SYSTEM'], alias='QUOTE_SYSTEM_HKEY') }},
    QUOTE_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {%- if c in date_columns %}
    ({{ parse_ts(c) }})::date as {{ c }},
    {%- elif c in ts_columns %}
    {{ parse_ts(c) }} as {{ c }},
    {%- else %}
    {{ c }},
    {%- endif %}
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
