{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER STANDARD-MODEL sat() for SAT_AGREEMENT_COMMERCIAL_TERMS (HUB_AGREEMENT grain) -- single contributing table.
-- Uses custom sat_multi_source instead of automate_dv.sat (source_model passed as a list; DBT_RUN_TS carried).

{%- set yaml_metadata -%}
source_model:
  - 'stg2_sat_bjaz_intermediary__agreement_commercial_terms'
src_pk: 'AGREEMENT_HKEY'
src_payload:
  - 'COMMISSIONSTRUCTURE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_sat_bjaz_intermediary__agreement_commercial_terms: 'OPUS_PARTNER'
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
                        'stg2_sat_bjaz_intermediary__agreement_commercial_terms': ['COMMISSIONSTRUCTURE']
                    }) }}
