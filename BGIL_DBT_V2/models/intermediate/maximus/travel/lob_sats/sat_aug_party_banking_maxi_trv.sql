{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_PARTY_BANKING_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__aug_party_banking'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'APPROVED_OR_REJECTED_BY'
  - 'APPROVED_OR_REJECTED_DATE'
  - 'BANK_DETAIL_REMARKS'
  - 'BANK_VERIFIED_ACCOUNT_HOLDER_NAME'
  - 'NEFT_VERIFICATION_STATUS'
  - 'PENNY_DROP_NAME_MATCH_SCORE'
  - 'PENNY_DROP_WAIVED_INDICATOR'
  - 'REFUND_TO_BANK_GUARANTEE_HOLDER_ACCOUNT_REFERENCE'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
