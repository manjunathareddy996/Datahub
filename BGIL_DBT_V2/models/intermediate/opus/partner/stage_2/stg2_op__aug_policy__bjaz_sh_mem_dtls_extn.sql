{{ config(materialized='view') }}
-- stg2 for SAT_AUG_POLICY (Opus Partner), source BJAZ_SH_MEM_DTLS_EXTN: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_policy; never coalesced. Multi-active key = MEMBER_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_sh_mem_dtls_extn'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'MEMBER_SEQUENCE'
      - 'CUMULATIVE_AMT'
      - 'CUMM_BONUS'
      - 'CUMM_BONUS_AMT_COMP'
      - 'CUMM_BONUS_AMT_WIDER'
      - 'CUMM_BONUS_COMP'
      - 'CUMM_BONUS_WIDER'
      - 'INCEPTION_DATE'
      - 'PREVIOUS_CUM_AMOUNT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (contract_id)"
  MEMBER_SEQUENCE: "member_no"
  CUMULATIVE_AMT: "cast(null as varchar)"
  CUMM_BONUS: "cast(null as varchar)"
  CUMM_BONUS_AMT_COMP: "cast(null as varchar)"
  CUMM_BONUS_AMT_WIDER: "cast(null as varchar)"
  CUMM_BONUS_COMP: "cast(null as varchar)"
  CUMM_BONUS_WIDER: "cast(null as varchar)"
  INCEPTION_DATE: "inception_date"
  PREVIOUS_CUM_AMOUNT: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_SH_MEM_DTLS_EXTN'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
