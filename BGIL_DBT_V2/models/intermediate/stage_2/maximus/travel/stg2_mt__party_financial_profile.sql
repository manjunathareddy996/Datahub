{{ config(materialized='view') }}
-- stg2 for PARTY_FINANCIAL_PROFILE_MT: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_financial_profile_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_financial_profile_mt'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CREDIT_SCORE'
      - 'INCOME_SOURCE'
      - 'BANKING_DETAILS_NARRATIVE'
      - 'CHEQUE_RECEIPTING_BLOCKED_INDICATOR'
      - 'CHEQUE_RECEIPTING_BLOCK_REASON'
      - 'CREDIT_CARD_DETAILS_NARRATIVE'
      - 'CREDIT_LIMIT_REFERENCE'
      - 'HIGH_NET_WORTH_INDIVIDUAL_INDICATOR'
      - 'INCOME_SEGMENT'
      - 'INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR'
      - 'LOWER_TDS_CERTIFICATE_REFERENCE'
      - 'MONTHLY_INCOME_DECLARED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
