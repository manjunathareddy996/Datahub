{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_LEGAL_PANEL_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__party_legal_panel'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
