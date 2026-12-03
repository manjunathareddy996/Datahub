{{ config(materialized='incremental') }}
-- MAXIMUS PARTNER sat() for SAT_COMMON_ADDRESS.
-- Writes the SAME physical table as partner_dv_dbt's model of the same name: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY Maximus's sources and only the
-- payload Maximus populates, which is what removes any need to back-patch the other project.
-- Source: satfeed_mp_sat__common_address, which STITCHES the 3 stg2s (stg2_mp__pd_addr,
-- stg2_mp__pd_party_addr_prop_pv, stg2_mp__pd_prop_sp_pv) into one row per LOCATION_HKEY
-- instead of the sat unioning them.
{%- set yaml_metadata -%}
source_model:
  - 'satfeed_mp_sat__common_address'
src_pk: 'LOCATION_HKEY'
src_payload:
  - 'ADDRESS_LINE_1'
  - 'ADDRESS_LINE_2'
  - 'ADDRESS_LINE_3'
  - 'CARE_OF_NAME'
  - 'CITY'
  - 'COUNTRY_NAME'
  - 'DISTRICT'
  - 'LANDMARK'
  - 'LOCALITY'
  - 'POSTAL_CODE'
  - 'POST_OFFICE_NAME'
  - 'STATE_NAME'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  satfeed_mp_sat__common_address: 'MAXIMUS_PARTNER'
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
                        'satfeed_mp_sat__common_address': ['ADDRESS_LINE_1', 'ADDRESS_LINE_2', 'ADDRESS_LINE_3', 'CARE_OF_NAME', 'CITY', 'COUNTRY_NAME', 'DISTRICT', 'LANDMARK', 'LOCALITY', 'POSTAL_CODE', 'POST_OFFICE_NAME', 'STATE_NAME']
                    }) }}
