{{ config(materialized='incremental') }}
-- AutomateDV sat for CLAIM_FNOL_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__claim_fnol'
src_pk: 'CLAIM_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ADD_ON_CLAIM_ELECTED_INDICATOR'
  - 'CLAIM_PERSON_NAME'
  - 'DELAYED_INTIMATION_REASON'
  - 'FNOL_CHANNEL'
  - 'FNOL_TIME'
  - 'INTIMATED_CAUSE_OF_CLAIM'
  - 'PRELIMINARY_LOSS_DESCRIPTION'
  - 'PRELIMINARY_LOSS_ESTIMATE'
  - 'REGISTRATION_FLAGS'
  - 'REPORTED_BY_CONTACT'
  - 'REPORTED_BY_EMAIL'
  - 'REPORTED_BY_NAME'
  - 'SELF_SERVICE_INDICATOR'
  - 'THIRD_PARTY_INVOLVEMENT_INDICATOR'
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
