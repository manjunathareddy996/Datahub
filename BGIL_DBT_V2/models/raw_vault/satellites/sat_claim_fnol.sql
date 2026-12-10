{{ config(materialized='incremental') }}
-- Merged SAT_CLAIM_FNOL: one active row per CLAIM_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). CLAIM_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_claim_fnol, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_fnol'
src_pk: 'CLAIM_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_HKEY'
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
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
