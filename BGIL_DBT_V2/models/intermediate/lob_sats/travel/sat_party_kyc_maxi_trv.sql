{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_KYC_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__party_kyc'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'CKYC_DETAILS_NARRATIVE'
  - 'CKYC_NUMBER_HELD_DECLARED_INDICATOR'
  - 'CKYC_REGISTRATION_STATUS'
  - 'KYC_COMPLETION_DATE'
  - 'KYC_DETAILS_DESCRIPTION'
  - 'KYC_DETAIL_DESCRIPTION'
  - 'KYC_RELATED_DETAILS_DESCRIPTION'
  - 'KYC_STATUS'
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
