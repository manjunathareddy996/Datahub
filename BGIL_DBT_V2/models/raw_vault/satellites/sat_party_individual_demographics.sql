{{ config(materialized='incremental') }}
-- Merged SAT_PARTY_INDIVIDUAL_DEMOGRAPHICS: one active row per PARTY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_party_individual_demographics, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_party_individual_demographics'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'AGE_BAND'
  - 'ANNUAL_HOUSEHOLD_INCOME'
  - 'ANNUAL_INCOME'
  - 'BASICQUALIFICATIONDETAILS'
  - 'BASIC_QUALIFICATION_BOARD_NAME'
  - 'BASIC_QUALIFICATION_DETAILS'
  - 'BASIC_QUALIFICATION_ROLL_NUMBER'
  - 'DATE_OF_MARRIAGE'
  - 'DESIGNATION'
  - 'EDUCATIONAL_INSTITUTE_NAME'
  - 'EDUCATIONAL_QUALIFICATION'
  - 'EDUCATIONINSTITUTENAME'
  - 'FATHERORSPOUSENAME'
  - 'FATHER_NAME'
  - 'HIGHEST_DEGREE'
  - 'INCOMEBANDLOWERBOUND'
  - 'INCOMEBANDUPPERBOUND'
  - 'MARITAL_STATUS'
  - 'MARRIAGE_ANNIVERSARY_DATE'
  - 'MATRICULATIONQUALIFICATIONDETAIL'
  - 'MONTHLYGROSSINCOME'
  - 'MOTHERSMAIDENNAME'
  - 'MOTHER_MAIDEN_NAME'
  - 'NOMINEE_DETAILS_DESCRIPTION'
  - 'NUMBER_OF_CHILDREN'
  - 'NUMBER_OF_DAUGHTERS'
  - 'NUMBER_OF_SONS'
  - 'OCCUPATIONCODE'
  - 'OCCUPATIONLIST'
  - 'OCCUPATION_DESCRIPTION'
  - 'OTHEROCCUPATION'
  - 'OTHERQUALIFICATION'
  - 'OTHER_QUALIFICATION_DESCRIPTION'
  - 'OTHER_RELATIONSHIP_DESCRIPTION'
  - 'PERSONAL_DETAILS_DESCRIPTION'
  - 'POSTGRADUATE_QUALIFICATION'
  - 'PROFESSIONAL_QUALIFICATION'
  - 'QUALIFICATIONBOARDNAME'
  - 'QUALIFICATIONDETAIL'
  - 'QUALIFICATIONPASSINGMONTH'
  - 'QUALIFICATION_DETAILS'
  - 'QUALIFICATION_MONTH_OF_PASSING'
  - 'RELATIONSHIP_TO_PRIMARY_INSURED'
  - 'SPOUSE_NAME'
  - 'UNDERGRADUATE_QUALIFICATION'
  - 'VEHICLE_OWNED_INDICATOR'
  - 'YEARS_IN_CITY'
  - 'YEAR_OF_PASSING_QUALIFICATION'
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
