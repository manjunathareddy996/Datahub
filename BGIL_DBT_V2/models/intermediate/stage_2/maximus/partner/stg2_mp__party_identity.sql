{{ config(materialized='view') }}
-- stg2 for PARTY_IDENTITY_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_identity_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_identity_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AGE'
      - 'COUNTRY_OF_BIRTH'
      - 'COUNTRY_OF_RESIDENCE'
      - 'DATE_OF_BIRTH'
      - 'DATE_OF_DEATH'
      - 'FIRST_NAME'
      - 'GENDER_CODE'
      - 'LAST_NAME'
      - 'MIDDLE_NAME'
      - 'NATIONALITY'
      - 'PARTY_FULL_NAME'
      - 'PARTY_LEGAL_NAME'
      - 'PARTY_ORIGINATION_DATE'
      - 'PARTY_STATUS'
      - 'PARTY_SUB_TYPE_CODE'
      - 'PARTY_TYPE_CODE'
      - 'SALUTATION'
      - 'BENEFICIARYNAMELIST'
      - 'BLOCKUNBLOCKSTATUS'
      - 'CLAIMAPPLICANTDATEOFBIRTH'
      - 'CLAIMAPPLICANTNAME'
      - 'CLAIMAPPLICANTSALUTATION'
      - 'COUNTRYOFCITIZENSHIP'
      - 'PARTYENDDATE'
      - 'PARTYREMARKS'
      - 'RECORDEFFECTIVEDATE'
      - 'RECORDENDDATE'
      - 'SOURCELASTMODIFIEDDATE'
      - 'STATUSREASONOTHERDETAIL'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
