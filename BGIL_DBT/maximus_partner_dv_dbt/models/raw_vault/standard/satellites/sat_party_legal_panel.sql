{{ config(materialized='incremental') }}

-- MAXIMUS PARTNER sat() for SAT_PARTY_LEGAL_PANEL.
-- Writes the SAME physical table as partner_dv_dbt's model of the same name: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY Maximus's sources and only the
-- payload Maximus populates, which is what removes any need to back-patch the other project.

-- MERGED: includes the former SAT_AUG_PARTY_LEGAL_PANEL payload (AVERAGEINSURERCASEALLOCATIONCOUNT, AVERAGETOTALCASEALLOCATIONCOUNT, COURTBENCHNAME, COURTNAME, ECOURTMAPPEDINDICATOR, MACT_CASES_HANDLED_OTHER_COMPANY_COUNT, NOOFBRIEFS).
{%- set yaml_metadata -%}
source_model: 'stg2_mp__pd_prop_sp_pv'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'ADVOCATE_TYPE'
  - 'BAR_COUNCIL_NAME'
  - 'BAR_ENROLMENT_NUMBER'
  - 'JUNIORS_COUNT'
  - 'PANEL_CATEGORY'
  - 'PENDINGCASESCOUNT'
  - 'AVERAGEINSURERCASEALLOCATIONCOUNT'
  - 'AVERAGETOTALCASEALLOCATIONCOUNT'
  - 'COURTBENCHNAME'
  - 'COURTNAME'
  - 'ECOURTMAPPEDINDICATOR'
  - 'MACT_CASES_HANDLED_OTHER_COMPANY_COUNT'
  - 'NOOFBRIEFS'
src_hashdiff: 'HASHDIFF_PARTY_LEGAL_PANEL'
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
