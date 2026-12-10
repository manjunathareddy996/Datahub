{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_INDIVIDUAL_DEMOGRAPHICS_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__party_individual_demographics'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
