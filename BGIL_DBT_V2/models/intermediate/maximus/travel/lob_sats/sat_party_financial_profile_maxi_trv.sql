{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_FINANCIAL_PROFILE_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__party_financial_profile'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
