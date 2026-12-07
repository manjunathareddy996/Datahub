{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER+KYC STANDARD-MODEL sat() for SAT_POLICY_PREMIUM_SUMMARY (HUB_POLICY grain) -- stitch-backed, 2 table(s).
-- Source: stg2_policy_premium_summary_ptr (ONE stg2 over stitch_policy_premium_summary_ptr, which
-- stitches BJAZ_T_KYC_INCOMING and BJAZ_T_KYC_OCR). Replaces the former union of
-- stg2_sat_bjaz_t_kyc_incoming__policy_premium_summary / stg2_sat_bjaz_t_kyc_ocr__policy_premium_summary.
-- GROSS_PREMIUM priority: KYC_INCOMING first, then KYC_OCR.

{%- set yaml_metadata -%}
source_model:
  - 'stg2_policy_premium_summary_ptr'
src_pk: 'POLICY_HKEY'
src_payload:
  - 'GROSS_PREMIUM'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_policy_premium_summary_ptr: 'OPUS_PARTNER'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_policy_premium_summary_ptr': ['GROSS_PREMIUM']
                    }) }}
