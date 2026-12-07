{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_PARTY_FINANCIAL_PROFILE.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- The sibling does not build this satellite, so this build ESTABLISHES its contract
-- (BUILD_RULES 7.3): bare HASHDIFF, PARTY_HKEY, single-active.

-- MERGED: includes the former SAT_AUG_PARTY_FINANCIAL_PROFILE payload (BANKING_DETAILS_NARRATIVE, CHEQUE_RECEIPTING_BLOCKED_INDICATOR, CHEQUE_RECEIPTING_BLOCK_REASON, CREDIT_CARD_DETAILS_NARRATIVE, CREDIT_LIMIT_REFERENCE, HIGH_NET_WORTH_INDIVIDUAL_INDICATOR, INCOME_SEGMENT, INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR, LOWER_TDS_CERTIFICATE_REFERENCE, MONTHLY_INCOME_DECLARED).
{%- set yaml_metadata -%}
source_model: 'satfeed_mt_sat_party_financial_profile'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'CREDIT_SCORE'
  - 'INCOME_SOURCE'
  - 'BANKING_DETAILS_NARRATIVE'
  - 'CHEQUE_RECEIPTING_BLOCKED_INDICATOR'
  - 'CHEQUE_RECEIPTING_BLOCK_REASON'
  - 'CREDIT_CARD_DETAILS_NARRATIVE'
  - 'CREDIT_LIMIT_REFERENCE'
  - 'HIGH_NET_WORTH_INDIVIDUAL_INDICATOR'
  - 'INCOME_SEGMENT'
  - 'INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR'
  - 'LOWER_TDS_CERTIFICATE_REFERENCE'
  - 'MONTHLY_INCOME_DECLARED'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                      src_payload=metadata_dict['src_payload'],
                      src_hashdiff=metadata_dict['src_hashdiff'],
                      src_ldts=metadata_dict['src_ldts'],
                      src_source=metadata_dict['src_source'],
                      source_model=metadata_dict['source_model']) }}
