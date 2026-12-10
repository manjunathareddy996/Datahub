{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_PAYOUT_PROFILE_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__party_payout_profile'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'GST_APPLICABLE_INDICATOR'
  - 'PAYOUTHOLDREASON'
  - 'TDSAPPLICABLEINDICATOR'
  - 'TDS_RATE'
  - 'DEFAULTCREDITGLACCOUNTCODE'
  - 'DEFAULTDEBITGLACCOUNTCODE'
  - 'FLOAT_ACCOUNT_ACCESS_INDICATOR'
  - 'FLOATREPLENISHMENTCONDITION'
  - 'INTERIMPAYMENTINDICATOR'
  - 'LOWER_TDS_CERTIFICATE_REFERENCE'
  - 'PAYCLAIMSCANCELMONTHLYINDICATOR'
  - 'PAYEECODE'
  - 'PAYEENAME'
  - 'PAYEETYPE'
  - 'PAYMENTDETAILSDESCRIPTION'
  - 'PAYMENT_MODE'
  - 'PAYMENTPLAN'
  - 'PAYMENTSCHEDULE'
  - 'REWARD_SCHEME_APPLICABLE_INDICATOR'
  - 'SERVICETAXAPPLICABLEINDICATOR'
  - 'TDSCERTIFICATEISSUEDATE'
  - 'TDSCERTIFICATENUMBER'
  - 'TDSCERTIFICATETYPE'
  - 'TDS_CODE'
  - 'TDS_CODE_DESCRIPTION'
  - 'TDSDETAILDESCRIPTION'
  - 'TDSSECTIONCODE'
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
