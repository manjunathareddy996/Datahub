{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_AGENT_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_lnk_role_agent_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_lnk_role_agent_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AGENT_CODE'
      - 'LICENCE_CATEGORY'
      - 'LICENCE_EXPIRY_DATE'
      - 'LICENCE_ISSUE_DATE'
      - 'AFFINITYPARTNEREMPLOYEEINDICATOR'
      - 'AUTHORISEDPERSONNUMBER'
      - 'DSAINDICATOR'
      - 'INTERMEDIARY_LICENCE_NUMBER'
      - 'IRDAICATEGORY'
      - 'IRDAIPRIMARYPROFESSION'
      - 'IRDAIUNIQUEIDENTIFIER'
      - 'LICENCEDETAIL'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
