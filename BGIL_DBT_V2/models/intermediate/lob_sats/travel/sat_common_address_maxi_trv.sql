{{ config(materialized='incremental') }}
-- AutomateDV sat for COMMON_ADDRESS_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__common_address'
src_pk: 'LOCATION_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ADDRESS_TYPE_CODE'
  - 'CARE_OF_NAME'
  - 'CITY'
  - 'COUNTRY_CODE'
  - 'COUNTRY_NAME'
  - 'DISTRICT'
  - 'LANDMARK'
  - 'LOCALITY'
  - 'POSTAL_CODE'
  - 'POST_OFFICE_NAME'
  - 'STATE_CODE'
  - 'STATE_NAME'
  - 'ADDRESS'
  - 'FULL_ADDRESS_TEXT'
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
