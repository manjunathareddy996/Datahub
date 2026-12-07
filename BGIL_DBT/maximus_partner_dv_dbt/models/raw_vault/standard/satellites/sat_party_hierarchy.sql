{{ config(materialized='incremental') }}

-- MAXIMUS PARTNER sat() for SAT_PARTY_HIERARCHY.
-- Writes the SAME physical table as partner_dv_dbt's model of the same name: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY Maximus's sources and only the
-- payload Maximus populates, which is what removes any need to back-patch the other project.

-- MERGED: includes the former SAT_AUG_PARTY_HIERARCHY payload (BRANCHMANAGERUSERIDENTIFIER, DISTRIBUTIONCLASSIFICATION, DISTRIBUTORCODE, RELATIONSHIP_ASSOCIATE_EMPLOYEE_CODE, SELLINGDEALERREFERENCE, SERVICINGAGENTREFERENCE, TECHNICALSECTIONCODE, TRANSFERCASEINDICATOR, TRANSFER_INDICATOR, ZONECODE).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_mp__pd'
  - 'stg2_mp__pd_prop_sp_pv'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'HIERARCHY_LEVEL'
  - 'REPORTING_PARENT_REFERENCE'
  - 'BRANCHMANAGERUSERIDENTIFIER'
  - 'DISTRIBUTIONCLASSIFICATION'
  - 'DISTRIBUTORCODE'
  - 'RELATIONSHIP_ASSOCIATE_EMPLOYEE_CODE'
  - 'SELLINGDEALERREFERENCE'
  - 'SERVICINGAGENTREFERENCE'
  - 'TECHNICALSECTIONCODE'
  - 'TRANSFERCASEINDICATOR'
  - 'TRANSFER_INDICATOR'
  - 'ZONECODE'
src_hashdiff: 'HASHDIFF_PARTY_HIERARCHY'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_mp__pd: 'MAXIMUS_PARTNER'
  stg2_mp__pd_prop_sp_pv: 'MAXIMUS_PARTNER'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_mp__pd': ['REPORTING_PARENT_REFERENCE'],
                        'stg2_mp__pd_prop_sp_pv': ['HIERARCHY_LEVEL', 'REPORTING_PARENT_REFERENCE', 'BRANCHMANAGERUSERIDENTIFIER', 'DISTRIBUTIONCLASSIFICATION', 'DISTRIBUTORCODE', 'RELATIONSHIP_ASSOCIATE_EMPLOYEE_CODE', 'SELLINGDEALERREFERENCE', 'SERVICINGAGENTREFERENCE', 'TECHNICALSECTIONCODE', 'TRANSFERCASEINDICATOR', 'TRANSFER_INDICATOR', 'ZONECODE']
                    }) }}
