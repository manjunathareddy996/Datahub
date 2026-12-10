{{ config(materialized='view') }}
-- stg2 for RISK_PERSON_INSURED_OT: hashes RISK_OBJECT_HKEY and HASHDIFF on the stitched row (stitch_risk_person_insured_ot).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_risk_person_insured_ot'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'GENDER'
      - 'INSURED_MEMBER_NAME'
      - 'PRE_EXISTING_DISEASE_DESCRIPTION'
      - 'RELATIONSHIP_TO_PROPOSER'
      - 'DATE_OF_BIRTH'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
