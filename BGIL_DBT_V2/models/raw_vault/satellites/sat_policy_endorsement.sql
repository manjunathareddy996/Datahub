{{ config(materialized='incremental') }}
-- Merged SAT_POLICY_ENDORSEMENT: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = ENDORSEMENT_NUMBER.
-- Keyed on POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). POLICY_HKEY is kept as an extra column for joins to the parent.
-- Loads union_policy_endorsement (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_policy_endorsement);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_policy_endorsement'
src_pk: 'POLICY_SYSTEM_HKEY'
src_extra_columns:
  - 'POLICY_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'ENDORSEMENT_NUMBER'
src_payload:
  - 'ENDORSEMENT_NUMBER'
  - 'EFFECTIVE_DATE'
  - 'ENDORSEMENT_APPROVAL_DATE'
  - 'ENDORSEMENT_INVOICE_REFERENCE'
  - 'ENDORSEMENT_REASON'
  - 'ENDORSEMENT_REMARKS'
  - 'ENDORSEMENT_TYPE'
  - 'ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE'
  - 'PREMIUM_IMPACT_AMOUNT'
  - 'REVISED_SUM_INSURED_AMOUNT'
  - 'SUM_INSURED_IMPACT_AMOUNT'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.ma_sat(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_extra_columns=metadata_dict['src_extra_columns'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model']) }}
