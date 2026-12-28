{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_AUG_KYC_PARTY, PARTY grain, one row per PARTY_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_aug_kyc_party_opus_prtnr
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. PARTY_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = [
    'CONSENT_PLACE',
    'DOCUMENT_IMAGE_COUNT',
    'ENTITY_LEGAL_FORM_OTHER_DESCRIPTION',
    'FATHER_FIRST_NAME',
    'FATHER_LAST_NAME',
    'FATHER_MIDDLE_NAME',
    'FATHER_NAME_SALUTATION',
    'FATHER_OR_SPOUSE_NAME_TYPE_INDICATOR',
    'IDENTIFICATION_APPLICATION_RECEIVED_DATE',
    'IDENTIFICATION_APPLICATION_TYPE',
    'IDENTIFICATION_ISSUING_COUNTRY',
    'IDENTIFICATION_REGISTRY_LAST_UPDATED_DATE',
    'IN_PERSON_VERIFICATION_INDICATOR',
    'ISD_COUNTRY_CODE',
    'KYC_DEACTIVATION_DATE',
    'KYC_DEACTIVATION_REASON',
    'KYC_DECLARATION_PLACE',
    'KYC_VERSION',
    'LOCAL_ADDRESS_RECORD_COUNT',
    'MAIDEN_FIRST_NAME',
    'MAIDEN_LAST_NAME',
    'MAIDEN_MIDDLE_NAME',
    'MAIDEN_NAME_SALUTATION',
    'MOTHER_FIRST_NAME',
    'MOTHER_LAST_NAME',
    'MOTHER_MIDDLE_NAME',
    'MOTHER_NAME_SALUTATION',
    'PAN_HOLDER_CATEGORY',
    'PERFORM_KYC_VERIFICATION_CONSENT_INDICATOR',
    'RELATED_PERSON_COUNT',
    'RELATIVE_OR_GUARDIAN_NAME',
    'ROLE_DESCRIPTION_OTHERS',
    'USE_POA_NAME_AS_POLICY_NAME_CONSENT_INDICATOR',
    'USE_POI_NAME_AS_POLICY_NAME_CONSENT_INDICATOR',
    'VERIFICATION_MATCH_SCORE',
    'VERIFICATION_REQUESTED_NAME',
    'VERIFICATION_RESPONSE_CODE',
    'VERIFICATION_RESPONSE_DATE',
    'VERIFICATION_RESPONSE_MESSAGE',
    'VERIFICATION_RESULT_VALID_UNTIL_DATE',
    'VERIFICATION_RETURNED_NAME',
    'VERIFIED_AGE',
    'VERIFIED_CITIZENSHIP',
    'VERIFIED_DATE_OF_BIRTH',
    'VERIFIED_FATHER_NAME',
    'VERIFIED_FULL_NAME',
    'VERIFIED_GENDER_CODE',
    'VERIFIED_GIVEN_NAME',
    'VERIFIED_LEGAL_NAME',
    'VERIFIED_RELATIVE_NAME',
    'VERIFIED_SURNAME',
    'VERIFIED_TRADE_NAME'
] -%}
{%- set ts_columns = ['IDENTIFICATION_APPLICATION_RECEIVED_DATE', 'IDENTIFICATION_REGISTRY_LAST_UPDATED_DATE', 'KYC_DEACTIVATION_DATE', 'VERIFICATION_RESPONSE_DATE', 'VERIFICATION_RESULT_VALID_UNTIL_DATE'] -%}
{%- set date_columns = ['VERIFIED_DATE_OF_BIRTH'] -%}
{%- set sources = [
    {'model': 'sat_aug_kyc_party_opus_prtnr', 'system': 'OPUS', 'columns': ['CONSENT_PLACE', 'DOCUMENT_IMAGE_COUNT', 'ENTITY_LEGAL_FORM_OTHER_DESCRIPTION', 'FATHER_FIRST_NAME', 'FATHER_LAST_NAME', 'FATHER_MIDDLE_NAME', 'FATHER_NAME_SALUTATION', 'FATHER_OR_SPOUSE_NAME_TYPE_INDICATOR', 'IDENTIFICATION_APPLICATION_RECEIVED_DATE', 'IDENTIFICATION_APPLICATION_TYPE', 'IDENTIFICATION_ISSUING_COUNTRY', 'IDENTIFICATION_REGISTRY_LAST_UPDATED_DATE', 'IN_PERSON_VERIFICATION_INDICATOR', 'ISD_COUNTRY_CODE', 'KYC_DEACTIVATION_DATE', 'KYC_DEACTIVATION_REASON', 'KYC_DECLARATION_PLACE', 'KYC_VERSION', 'LOCAL_ADDRESS_RECORD_COUNT', 'MAIDEN_FIRST_NAME', 'MAIDEN_LAST_NAME', 'MAIDEN_MIDDLE_NAME', 'MAIDEN_NAME_SALUTATION', 'MOTHER_FIRST_NAME', 'MOTHER_LAST_NAME', 'MOTHER_MIDDLE_NAME', 'MOTHER_NAME_SALUTATION', 'PAN_HOLDER_CATEGORY', 'PERFORM_KYC_VERIFICATION_CONSENT_INDICATOR', 'RELATED_PERSON_COUNT', 'RELATIVE_OR_GUARDIAN_NAME', 'ROLE_DESCRIPTION_OTHERS', 'USE_POA_NAME_AS_POLICY_NAME_CONSENT_INDICATOR', 'USE_POI_NAME_AS_POLICY_NAME_CONSENT_INDICATOR', 'VERIFICATION_MATCH_SCORE', 'VERIFICATION_REQUESTED_NAME', 'VERIFICATION_RESPONSE_CODE', 'VERIFICATION_RESPONSE_DATE', 'VERIFICATION_RESPONSE_MESSAGE', 'VERIFICATION_RESULT_VALID_UNTIL_DATE', 'VERIFICATION_RETURNED_NAME', 'VERIFIED_AGE', 'VERIFIED_CITIZENSHIP', 'VERIFIED_DATE_OF_BIRTH', 'VERIFIED_FATHER_NAME', 'VERIFIED_FULL_NAME', 'VERIFIED_GENDER_CODE', 'VERIFIED_GIVEN_NAME', 'VERIFIED_LEGAL_NAME', 'VERIFIED_RELATIVE_NAME', 'VERIFIED_SURNAME', 'VERIFIED_TRADE_NAME']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        PARTY_HKEY,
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
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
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
        PARTY_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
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
