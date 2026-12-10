{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_INDIVIDUAL_DEMOGRAPHICS_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__party_individual_demographics'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
