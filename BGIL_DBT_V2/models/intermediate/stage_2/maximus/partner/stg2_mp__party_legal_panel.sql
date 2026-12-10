{{ config(materialized='view') }}
-- stg2 for PARTY_LEGAL_PANEL_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_legal_panel_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_legal_panel_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADVOCATE_TYPE'
      - 'BAR_COUNCIL_NAME'
      - 'BAR_ENROLMENT_NUMBER'
      - 'JUNIORS_COUNT'
      - 'PANEL_CATEGORY'
      - 'PENDINGCASESCOUNT'
      - 'AVERAGEINSURERCASEALLOCATIONCOUNT'
      - 'AVERAGETOTALCASEALLOCATIONCOUNT'
      - 'COURTBENCHNAME'
      - 'COURTNAME'
      - 'ECOURTMAPPEDINDICATOR'
      - 'MACT_CASES_HANDLED_OTHER_COMPANY_COUNT'
      - 'NOOFBRIEFS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
