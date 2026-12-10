{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_IDENTITY_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__party_identity'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
