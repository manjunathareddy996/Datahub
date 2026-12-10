{{ config(materialized='view') }}
-- stg2 for PARTY_INDIVIDUAL_DEMOGRAPHICS_MT: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_individual_demographics_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_individual_demographics_mt'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EDUCATIONAL_QUALIFICATION'
      - 'FATHER_NAME'
      - 'HIGHEST_DEGREE'
      - 'MARITAL_STATUS'
      - 'SPOUSE_NAME'
      - 'YEARS_IN_CITY'
      - 'AGE_BAND'
      - 'BASIC_QUALIFICATION_BOARD_NAME'
      - 'BASIC_QUALIFICATION_DETAILS'
      - 'BASIC_QUALIFICATION_ROLL_NUMBER'
      - 'DATE_OF_MARRIAGE'
      - 'EDUCATIONAL_INSTITUTE_NAME'
      - 'MOTHER_MAIDEN_NAME'
      - 'NOMINEE_DETAILS_DESCRIPTION'
      - 'NUMBER_OF_DAUGHTERS'
      - 'NUMBER_OF_SONS'
      - 'OTHER_QUALIFICATION_DESCRIPTION'
      - 'OTHER_RELATIONSHIP_DESCRIPTION'
      - 'PERSONAL_DETAILS_DESCRIPTION'
      - 'PROFESSIONAL_QUALIFICATION'
      - 'QUALIFICATION_DETAILS'
      - 'QUALIFICATION_MONTH_OF_PASSING'
      - 'RELATIONSHIP_TO_PRIMARY_INSURED'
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
