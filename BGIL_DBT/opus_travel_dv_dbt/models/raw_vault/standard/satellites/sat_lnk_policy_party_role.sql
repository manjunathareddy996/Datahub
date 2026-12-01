{{ config(materialized='incremental') }}
-- TRAVEL STANDARD-MODEL ma_sat_multi_source() for SAT_LNK_POLICY_PARTY_ROLE (parent LNK_POLICY_PARTY).
-- Writes the SAME physical table as opus_partner / opus_health / maximus_*: one shared vault.
-- Childkey is PARTY_ROLE_TYPE only (literal per link branch: 'premium-payer' for the payer keys,
-- 'policyholder' for BJAZ_TRV_LOADER_DATA.PART_ID). Travel source has no Role Sequence, Primary
-- Indicator or other role attributes, so the payload column is padded with NULL (src_column_map
-- is empty for every source). Flagged for the mapper, not fabricated.
-- Change detection groups by (POLICY_PARTY_HKEY, RECORD_SOURCE) and the watermark reads only
-- OPUS_TRAVEL_* rows, so other projects' rows on the shared table are never compared.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_lnk_policy_party_role_ba_trv_data_policy_dtls_payer'
  - 'stg2_lnk_policy_party_role_bjaz_trv_loader_data_part'
  - 'stg2_lnk_policy_party_role_bjaz_trv_loader_data_payer'
  - 'stg2_lnk_policy_party_role_bjaz_trv_loader_log_table_payer'
src_pk: 'POLICY_PARTY_HKEY'
src_cdk:
  - 'PARTY_ROLE_TYPE'
src_payload:
  - 'PRIMARY_INDICATOR'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_lnk_policy_party_role_ba_trv_data_policy_dtls_payer: 'OPUS_TRAVEL'
  stg2_lnk_policy_party_role_bjaz_trv_loader_data_part: 'OPUS_TRAVEL'
  stg2_lnk_policy_party_role_bjaz_trv_loader_data_payer: 'OPUS_TRAVEL'
  stg2_lnk_policy_party_role_bjaz_trv_loader_log_table_payer: 'OPUS_TRAVEL'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ ma_sat_multi_source(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model'],
                       src_record_source_map=metadata_dict['src_record_source_map'],
                       src_column_map={
                           'stg2_lnk_policy_party_role_ba_trv_data_policy_dtls_payer': [],
                           'stg2_lnk_policy_party_role_bjaz_trv_loader_data_part': [],
                           'stg2_lnk_policy_party_role_bjaz_trv_loader_data_payer': [],
                           'stg2_lnk_policy_party_role_bjaz_trv_loader_log_table_payer': []
                       }) }}
