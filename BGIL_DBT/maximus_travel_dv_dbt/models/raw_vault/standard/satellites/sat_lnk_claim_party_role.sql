{{ config(materialized='incremental') }}
-- MAXIMUS TRAVEL ma_sat() for SAT_LNK_CLAIM_PARTY_ROLE (parent LNK_CLAIM_PARTY).
-- Writes the SAME physical table as the OPUS_PARTNER build (opus_partner_dv_dbt):
-- separate projects, one shared vault. Contract matches that build: bare HASHDIFF,
-- CLAIM_PARTY_HKEY, multi-active on PARTY_ROLE_TYPE + ROLE_SEQUENCE.
-- PARTY_ROLE_TYPE carries the claim stake (CLAIM_RESERVE.RESERVESTAKE, CLMPTY / CLMRSK_PARTY.STAKECODE).
{%- set yaml_metadata -%}
source_model: 'satfeed_mt_sat_lnk_claim_party_role'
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
