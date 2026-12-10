{{ config(materialized='view') }}
-- stg2 for AUG_POLICY_RENEWAL_MT: hashes POLICY_HKEY and HASHDIFF on the stitched row (stitch_aug_policy_renewal_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_policy_renewal_mt'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EXPIRING_POLICY_INSURER_NAME'
      - 'RENEWAL_APPLICABLE_INDICATOR'
      - 'RENEWAL_INDICATOR'
      - 'RENEWAL_NOTICE_EXCEPTION_CLUSTER_NAME'
      - 'RENEWAL_QUOTE_GENERATED_INDICATOR'
      - 'REPLACED_POLICY_EXPIRY_DATE'
      - 'REPLACED_POLICY_INCEPTION_DATE'
      - 'REPLACED_POLICY_PRODUCT_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
