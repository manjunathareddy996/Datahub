{{ config(materialized='view') }}
-- stg2 for AUG_PARTY_RELATIONSHIP_PROFILE_MT: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_aug_party_relationship_profile_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_party_relationship_profile_mt'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EXISTING_CUSTOMER_DECLARED_INDICATOR'
      - 'RELATED_PARTY_REFERENCE'
      - 'RELATIONSHIP_WITH_EMPLOYEE'
      - 'RELATIONSHIP_WITH_HNI_CUSTOMER'
      - 'RELATIONSHIP_WITH_PRIVE_CUSTOMER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
