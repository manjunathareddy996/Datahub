{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_POLICY_HEADER.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- src_pk, grain and src_cdk are the SIBLING's exactly (BUILD_RULES 7.2 / 7.7). The
-- sibling builds this satellite on its standard track; where this map asks for a grain
-- the sibling does not carry, the SIBLING WINS and the difference is a modeller item
-- in the build report -- it is not resolved here.

-- MERGED: includes the former SAT_AUG_POLICY_HEADER payload (CBM_REFERENCE_NUMBER, COVER_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE, CRM_REFERENCE_NUMBER, DISTRIBUTION_CHANNEL_NAME, EXTERNAL_REFERENCE_DETAILS, EXTERNAL_REFERENCE_IDENTIFIER, OPERATING_UNIT_CODE, POLICY_INTIMATION_DATE, POLICY_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE, POLICY_TERM_UNIT, POLICY_UNIQUE_IDENTIFICATION_CODE, PREMIUM_PAYMENT_MODE, PREMIUM_PAYMENT_OPTION, PREMIUM_TRANSACTION_REFERENCE_NUMBER, REINSURANCE_PLACEMENT_PENDING_INDICATOR, SOURCE_POLICY_IDENTIFIER, SOURCE_RECORD_IDENTIFIER, SUM_INSURED_CURRENCY_CODE, SUM_INSURED_CURRENCY_EXCHANGE_RATE, SUM_INSURED_TOTAL_IN_BASE_CURRENCY, SUM_INSURED_TOTAL_IN_SUM_INSURED_CURRENCY, SUM_INSURED_TOTAL_IN_TRANSACTION_CURRENCY, UNDERWRITING_REFERRAL_REQUIRED_INDICATOR).
{%- set yaml_metadata -%}
source_model: 'satfeed_mt_sat_policy_header'
src_pk: 'POLICY_HKEY'
src_payload:
  - 'CO_INSURANCE_INDICATOR'
  - 'CURRENCY_CODE'
  - 'FIRST_YEAR_INDICATOR'
  - 'POLICYHOLDER_REFERENCE'
  - 'POLICY_CHANNEL_TYPE'
  - 'POLICY_REFERENCE_NUMBER'
  - 'POLICY_REMARKS'
  - 'POLICY_STATUS'
  - 'POLICY_SUB_STATUS'
  - 'POLICY_TERM'
  - 'POLICY_TYPE'
  - 'PREMIUM_FREQUENCY'
  - 'PREMIUM_PAYER_REFERENCE'
  - 'PRODUCT_REFERENCE'
  - 'RISK_END_TIME'
  - 'RISK_EXPIRY_DATE'
  - 'RISK_INCEPTION_DATE'
  - 'RISK_START_TIME'
  - 'SUM_INSURED_TOTAL'
  - 'CBM_REFERENCE_NUMBER'
  - 'COVER_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE'
  - 'CRM_REFERENCE_NUMBER'
  - 'DISTRIBUTION_CHANNEL_NAME'
  - 'EXTERNAL_REFERENCE_DETAILS'
  - 'EXTERNAL_REFERENCE_IDENTIFIER'
  - 'OPERATING_UNIT_CODE'
  - 'POLICY_INTIMATION_DATE'
  - 'POLICY_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE'
  - 'POLICY_TERM_UNIT'
  - 'POLICY_UNIQUE_IDENTIFICATION_CODE'
  - 'PREMIUM_PAYMENT_MODE'
  - 'PREMIUM_PAYMENT_OPTION'
  - 'PREMIUM_TRANSACTION_REFERENCE_NUMBER'
  - 'REINSURANCE_PLACEMENT_PENDING_INDICATOR'
  - 'SOURCE_POLICY_IDENTIFIER'
  - 'SOURCE_RECORD_IDENTIFIER'
  - 'SUM_INSURED_CURRENCY_CODE'
  - 'SUM_INSURED_CURRENCY_EXCHANGE_RATE'
  - 'SUM_INSURED_TOTAL_IN_BASE_CURRENCY'
  - 'SUM_INSURED_TOTAL_IN_SUM_INSURED_CURRENCY'
  - 'SUM_INSURED_TOTAL_IN_TRANSACTION_CURRENCY'
  - 'UNDERWRITING_REFERRAL_REQUIRED_INDICATOR'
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
