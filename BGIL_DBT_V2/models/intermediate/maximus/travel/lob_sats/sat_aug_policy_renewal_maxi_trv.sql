{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_POLICY_RENEWAL_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__aug_policy_renewal'
src_pk: 'POLICY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'EXPIRING_POLICY_INSURER_NAME'
  - 'RENEWAL_APPLICABLE_INDICATOR'
  - 'RENEWAL_INDICATOR'
  - 'RENEWAL_NOTICE_EXCEPTION_CLUSTER_NAME'
  - 'RENEWAL_QUOTE_GENERATED_INDICATOR'
  - 'REPLACED_POLICY_EXPIRY_DATE'
  - 'REPLACED_POLICY_INCEPTION_DATE'
  - 'REPLACED_POLICY_PRODUCT_CODE'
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
