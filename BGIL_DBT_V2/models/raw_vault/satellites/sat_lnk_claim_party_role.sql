{{ config(materialized='incremental') }}
-- Merged SAT_LNK_CLAIM_PARTY_ROLE (parent LNK_CLAIM_PARTY): multi-active satellite, as in the old Opus Partner
-- and Maximus Travel builds. Multi-active key (src_cdk) = PARTY_ROLE_TYPE + ROLE_SEQUENCE, both also in the payload.
-- Keyed on CLAIM_PARTY_SYSTEM_HKEY = hash(CLAIM_PARTY_HKEY, SOURCE_SYSTEM): each system has its own role set and
-- history, so a change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record
-- source column (no RECORD_SOURCE column). CLAIM_PARTY_HKEY is kept as an extra column for joins to LNK_CLAIM_PARTY.
-- Loads union_claim_party_role (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_claim_party_role);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_claim_party_role'
src_pk: 'CLAIM_PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_PARTY_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'PARTY_ROLE_TYPE'
  - 'ROLE_SEQUENCE'
src_payload:
  - 'PARTY_ROLE_TYPE'
  - 'ROLE_SEQUENCE'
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
