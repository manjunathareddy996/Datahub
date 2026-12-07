{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER+KYC STANDARD-MODEL sat() for SAT_COMMON_CONSENT (HUB_PARTY grain) -- union of 1 branch(es).
-- data_7: hist 'SCD2', childkey '', anchor parent 'HUB_PARTY'.
-- Payload rendered GLUED (DEC-01, anchor kind HUB read from data_7's parent field).
--
-- opus_partner_dv_dbt: written in this project's pattern -- incremental append, automate_dv.sat.
-- Shared table (OPUS + MAXIMUS partner): uses custom sat_multi_source instead of automate_dv.sat.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_sat_bjaz_t_ckyc_personal_dtls__common_consent'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'CONSENT_DATE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_sat_bjaz_t_ckyc_personal_dtls__common_consent: 'OPUS_PARTNER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_sat_bjaz_t_ckyc_personal_dtls__common_consent': ['CONSENT_DATE']
                    }) }}
