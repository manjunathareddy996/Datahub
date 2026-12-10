{{ config(materialized='view') }}
-- stg2 for PARTY_KYC_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_kyc_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_kyc_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CKYC_NUMBER'
      - 'CKYC_REGISTRATION_STATUS'
      - 'CKYCDETAILS'
      - 'CKYCNUMBERHELDINDICATOR'
      - 'HOSPITALDOCUMENTSAVAILABLEINDICATOR'
      - 'KYCDETAIL'
      - 'KYCRELATEDDETAIL'
      - 'OPTIONAL_PROOF_OF_POSSESSION_TYPE'
      - 'PANAADHAARLINKED'
      - 'PANAPPLIEDINDICATOR'
      - 'PANAPPNO'
      - 'PRIMARY_PROOF_OF_POSSESSION_TYPE'
      - 'PROOFOFADDRESSSTATUS'
      - 'PROOFOFIDENTITYSTATUS'
      - 'REQUIREDDOCUMENTSSUBMITTEDINDICATOR'
      - 'SERVICETAXCERTIFICATESUBMITTEDINDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
