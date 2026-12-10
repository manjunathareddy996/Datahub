{{ config(materialized='incremental') }}
-- AutomateDV sat for CLAIM_ASSESSMENT_SUMMARY_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__claim_assessment_summary'
src_pk: 'CLAIM_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'NET_ASSESSED_AMOUNT'
  - 'ADVISORY_COMMITTEE_REFERRAL_INDICATOR'
  - 'AT_FAULT_PARTY_DESCRIPTION'
  - 'LIVE_VIDEO_SURVEY_INDICATOR'
  - 'NON_MEDICAL_ADMISSIBILITY_COMMENTS'
  - 'NON_MEDICAL_ADMISSIBILITY_INDICATOR'
  - 'SAVINGS_AMOUNT'
  - 'SCRUTINY_STATUS'
  - 'SECTION_64VB_PREMIUM_REALISATION_STATUS'
  - 'SPOT_SURVEY_INDICATOR'
  - 'SURVEY_REQUIRED_INDICATOR'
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
