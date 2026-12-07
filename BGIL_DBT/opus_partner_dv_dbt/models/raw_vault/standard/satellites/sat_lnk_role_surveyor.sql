{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER STANDARD-MODEL sat() for SAT_LNK_ROLE_SURVEYOR (HUB_PARTY grain, role-special: 'surveyor').
-- Shared table (OPUS + MAXIMUS partner): uses custom sat_multi_source instead of automate_dv.sat.
-- MERGED: includes the former SAT_AUG_LNK_ROLE_SURVEYOR columns (HAS_IRDA_LICENCE_INDICATOR, IIISLA_MEM_NO, IIISLA_MEM_STATUS, SUR_LICENCE_EXP_DATE).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_rolesat_bjaz_clm_supp_extn__lnk_role_surveyor'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'IRDAI_SURVEYOR_LICENCE_NUMBER'
  - 'LICENCE_CATEGORY'
  - 'HAS_IRDA_LICENCE_INDICATOR'
  - 'IIISLA_MEM_NO'
  - 'IIISLA_MEM_STATUS'
  - 'SUR_LICENCE_EXP_DATE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_rolesat_bjaz_clm_supp_extn__lnk_role_surveyor: 'OPUS_PARTNER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_rolesat_bjaz_clm_supp_extn__lnk_role_surveyor': ['IRDAI_SURVEYOR_LICENCE_NUMBER', 'LICENCE_CATEGORY', 'SUR_LICENCE_EXP_DATE', 'IIISLA_MEM_NO', 'IIISLA_MEM_STATUS', 'HAS_IRDA_LICENCE_INDICATOR']
                    }) }}
