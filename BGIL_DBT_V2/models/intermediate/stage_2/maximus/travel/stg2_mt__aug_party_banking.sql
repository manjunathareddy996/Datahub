{{ config(materialized='view') }}
-- stg2 for AUG_PARTY_BANKING_MT: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_aug_party_banking_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_party_banking_mt'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'APPROVED_OR_REJECTED_BY'
      - 'APPROVED_OR_REJECTED_DATE'
      - 'BANK_DETAIL_REMARKS'
      - 'BANK_VERIFIED_ACCOUNT_HOLDER_NAME'
      - 'NEFT_VERIFICATION_STATUS'
      - 'PENNY_DROP_NAME_MATCH_SCORE'
      - 'PENNY_DROP_WAIVED_INDICATOR'
      - 'REFUND_TO_BANK_GUARANTEE_HOLDER_ACCOUNT_REFERENCE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
