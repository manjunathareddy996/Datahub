{{ config(materialized='incremental') }}
-- Merged SAT_PARTY_FINANCIAL_PROFILE: one active row per PARTY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_party_financial_profile, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_party_financial_profile'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'BANKING_DETAILS_NARRATIVE'
  - 'CHEQUE_RECEIPTING_BLOCKED_INDICATOR'
  - 'CHEQUE_RECEIPTING_BLOCK_REASON'
  - 'CREDIT_CARD_DETAILS_NARRATIVE'
  - 'CREDIT_LIMIT_REFERENCE'
  - 'CREDIT_SCORE'
  - 'DECLAREDINCOMEAMOUNT'
  - 'HIGH_NET_WORTH_INDIVIDUAL_INDICATOR'
  - 'INCOME_SEGMENT'
  - 'INCOME_SOURCE'
  - 'INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR'
  - 'LOWER_TDS_CERTIFICATE_REFERENCE'
  - 'MONTHLY_INCOME_DECLARED'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
