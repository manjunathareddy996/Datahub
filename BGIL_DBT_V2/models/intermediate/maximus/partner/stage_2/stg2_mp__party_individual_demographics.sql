{{ config(materialized='view') }}
-- stg2 for PARTY_INDIVIDUAL_DEMOGRAPHICS_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_individual_demographics_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_individual_demographics_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ANNUAL_INCOME'
      - 'DESIGNATION'
      - 'EDUCATIONAL_QUALIFICATION'
      - 'FATHER_NAME'
      - 'HIGHEST_DEGREE'
      - 'MARITAL_STATUS'
      - 'OCCUPATIONCODE'
      - 'OCCUPATION_DESCRIPTION'
      - 'SPOUSE_NAME'
      - 'VEHICLE_OWNED_INDICATOR'
      - 'YEARS_IN_CITY'
      - 'BASICQUALIFICATIONDETAILS'
      - 'BASIC_QUALIFICATION_ROLL_NUMBER'
      - 'EDUCATIONINSTITUTENAME'
      - 'FATHERORSPOUSENAME'
      - 'INCOMEBANDLOWERBOUND'
      - 'INCOMEBANDUPPERBOUND'
      - 'MARRIAGE_ANNIVERSARY_DATE'
      - 'MATRICULATIONQUALIFICATIONDETAIL'
      - 'MONTHLYGROSSINCOME'
      - 'MOTHERSMAIDENNAME'
      - 'NUMBER_OF_DAUGHTERS'
      - 'NUMBER_OF_SONS'
      - 'OCCUPATIONLIST'
      - 'OTHEROCCUPATION'
      - 'OTHERQUALIFICATION'
      - 'PERSONAL_DETAILS_DESCRIPTION'
      - 'POSTGRADUATE_QUALIFICATION'
      - 'PROFESSIONAL_QUALIFICATION'
      - 'QUALIFICATIONBOARDNAME'
      - 'QUALIFICATIONDETAIL'
      - 'QUALIFICATIONPASSINGMONTH'
      - 'UNDERGRADUATE_QUALIFICATION'
      - 'YEAR_OF_PASSING_QUALIFICATION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
