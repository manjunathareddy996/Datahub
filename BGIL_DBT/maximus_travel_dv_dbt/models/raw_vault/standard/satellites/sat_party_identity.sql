{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_PARTY_IDENTITY.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- src_pk, grain and src_cdk are the SIBLING's exactly (BUILD_RULES 7.2 / 7.7). The
-- sibling builds this satellite on its standard track; where this map asks for a grain
-- the sibling does not carry, the SIBLING WINS and the difference is a modeller item
-- in the build report -- it is not resolved here.

-- MERGED: includes the former SAT_AUG_PARTY_IDENTITY payload (CREATED_BY_USER_REFERENCE, GUARDIAN_NAME, PARTY_COUNTRY, RECORD_LAST_MODIFIED_DATE, SOURCE_REFERENCE_CODE).
{%- set yaml_metadata -%}
source_model: 'satfeed_mt_sat_party_identity'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'AGE'
  - 'COUNTRY_OF_BIRTH'
  - 'COUNTRY_OF_RESIDENCE'
  - 'DATE_OF_BIRTH'
  - 'FIRST_NAME'
  - 'GENDER_CODE'
  - 'LAST_NAME'
  - 'MIDDLE_NAME'
  - 'NATIONALITY'
  - 'PARTY_FULL_NAME'
  - 'PARTY_LEGAL_NAME'
  - 'PARTY_STATUS'
  - 'PARTY_SUB_TYPE_CODE'
  - 'PARTY_TYPE_CODE'
  - 'SALUTATION'
  - 'CREATED_BY_USER_REFERENCE'
  - 'GUARDIAN_NAME'
  - 'PARTY_COUNTRY'
  - 'RECORD_LAST_MODIFIED_DATE'
  - 'SOURCE_REFERENCE_CODE'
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
