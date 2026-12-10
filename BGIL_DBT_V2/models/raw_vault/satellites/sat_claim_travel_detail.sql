{{ config(materialized='incremental') }}
-- Merged SAT_CLAIM_TRAVEL_DETAIL: one active row per CLAIM_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). CLAIM_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_claim_travel_detail, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_travel_detail'
src_pk: 'CLAIM_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ACCIDENTAL_INDICATOR'
  - 'AFFECTED_ITEMS_DESCRIPTION'
  - 'BAGGAGE_DELIVERY_DATE'
  - 'BAGGAGE_DELIVERY_TIME'
  - 'BENEFIT_DAYS_AVAILED'
  - 'CLAIMED_EVENT_DURATION'
  - 'CLAIM_LINE_INSURED_PERSON_RELATIONSHIP'
  - 'CLAIM_SUB_TYPE'
  - 'COUNTRY_OF_INCIDENT'
  - 'CURRENCY_OF_LOSS'
  - 'INCIDENT_DATE'
  - 'INCIDENT_DESCRIPTION'
  - 'INCIDENT_TIME'
  - 'LOSS_AMOUNT_FOREIGN'
  - 'LOSS_AMOUNT_INR'
  - 'NUMBER_OF_BAGS_AFFECTED'
  - 'PURPOSE_OF_VISIT'
  - 'RELEASE_DATE'
  - 'RELEASE_TIME'
  - 'TRIP_DESTINATION_COUNTRY'
  - 'WEATHER_CONDITION_AT_INCIDENT'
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
