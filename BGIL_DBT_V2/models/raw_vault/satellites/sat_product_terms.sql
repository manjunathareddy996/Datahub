{{ config(materialized='incremental') }}
-- Merged SAT_PRODUCT_TERMS: one active row per PRODUCT_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PRODUCT_SYSTEM_HKEY = hash(PRODUCT_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PRODUCT_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_product_terms, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_product_terms'
src_pk: 'PRODUCT_SYSTEM_HKEY'
src_extra_columns:
  - 'PRODUCT_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'AGE_ELIGIBILITY_BYPASS_INDICATOR'
  - 'CFT_ELIGIBLE_INDICATOR'
  - 'CHILD_POLICY_MAXIMUM_DURATION'
  - 'FAMILY_DEFINITION'
  - 'FREE_LOOK_PERIOD'
  - 'GEOGRAPHY_RESTRICTION'
  - 'MAXIMUM_ENTRY_AGE'
  - 'MAXIMUM_POLICY_TERM'
  - 'MINIMUM_ENTRY_AGE'
  - 'MINIMUM_POLICY_TERM'
  - 'MULTI_YEAR_INDICATOR'
  - 'PLAN_GEOGRAPHICAL_ZONE'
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
