{{ config(materialized='incremental') }}
-- Merged SAT_LNK_CLAIM_PARTY_ROLE (parent LNK_CLAIM_PARTY): multi-active satellite, as in the old Opus Partner
-- and Maximus Travel builds. Multi-active key (src_cdk) = PARTY_ROLE_TYPE + ROLE_SEQUENCE, both also in the payload.
-- Loads union_claim_party_role (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model: 'union_claim_party_role'
src_pk: 'CLAIM_PARTY_HKEY'
src_cdk:
  - 'PARTY_ROLE_TYPE'
  - 'ROLE_SEQUENCE'
src_payload:
  - 'PARTY_ROLE_TYPE'
  - 'ROLE_SEQUENCE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.ma_sat(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model']) }}
