{{ config(materialized='view') }}
-- stg2 for HUB_PRODUCT: old stg2_product_definition via stitch_product_definition source OPUS_PARTNER_BJAZ_CTNGY_FF_DTLS_EXTN
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_ctngy_ff_dtls_extn'
hashed_columns:
  PRODUCT_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "scheme_code"
  PARENT_NK: "'HUB_PRODUCT|' || (scheme_code)"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
