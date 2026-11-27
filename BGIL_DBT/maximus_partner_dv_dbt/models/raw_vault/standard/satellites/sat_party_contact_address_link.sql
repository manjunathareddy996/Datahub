{{ config(materialized='incremental') }}

-- MAXIMUS PARTNER ma_sat() for SAT_PARTY_CONTACT_ADDRESS_LINK.
-- Writes the SAME physical table as partner_dv_dbt's model of the same name: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY Maximus's sources and only the
-- payload Maximus populates, which is what removes any need to back-patch the other project.
-- Shared table (OPUS + MAXIMUS partner): uses custom ma_sat_multi_source instead of automate_dv.ma_sat.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_mp_up__pd_prop_sp_pv__party_contact_address_link'
src_pk: 'PARTY_LOCATION_HKEY'
src_cdk:
  - 'ADDRESS_USAGE_TYPE'
src_payload:
  - 'ADDRESSUSAGETYPE'
  - 'PRIMARY_ADDRESS_INDICATOR'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_mp_up__pd_prop_sp_pv__party_contact_address_link: 'MAXIMUS_PARTNER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ ma_sat_multi_source(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model'],
                       src_record_source_map=metadata_dict['src_record_source_map'],
                       src_column_map={
                        'stg2_mp_up__pd_prop_sp_pv__party_contact_address_link': ['ADDRESS_USAGE_TYPE', 'ADDRESSUSAGETYPE', 'PRIMARY_ADDRESS_INDICATOR']
                    }) }}
