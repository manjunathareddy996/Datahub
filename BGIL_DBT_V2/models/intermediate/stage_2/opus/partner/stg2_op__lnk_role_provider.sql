{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_PROVIDER_OP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_lnk_role_provider_op).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_lnk_role_provider_op'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EMPANELMENT_DATE'
      - 'EMPANELMENT_STATUS'
      - 'NETWORK_INDICATOR'
      - 'PREFERRED_PROVIDER_INDICATOR'
      - 'PROVIDER_TYPE'
      - 'RE_EMPANELMENT_DUE_DATE'
      - 'SPECIALISATION'
      - 'SUPPLIER_ID'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
