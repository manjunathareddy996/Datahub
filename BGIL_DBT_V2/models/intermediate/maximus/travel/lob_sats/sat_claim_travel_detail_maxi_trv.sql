{{ config(materialized='incremental') }}
-- AutomateDV sat for CLAIM_TRAVEL_DETAIL_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__claim_travel_detail'
src_pk: 'CLAIM_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'CLAIM_SUB_TYPE'
  - 'COUNTRY_OF_INCIDENT'
  - 'CURRENCY_OF_LOSS'
  - 'INCIDENT_DATE'
  - 'LOSS_AMOUNT_FOREIGN'
  - 'LOSS_AMOUNT_INR'
  - 'ACCIDENTAL_INDICATOR'
  - 'AFFECTED_ITEMS_DESCRIPTION'
  - 'BAGGAGE_DELIVERY_DATE'
  - 'BAGGAGE_DELIVERY_TIME'
  - 'BENEFIT_DAYS_AVAILED'
  - 'CLAIMED_EVENT_DURATION'
  - 'CLAIM_LINE_INSURED_PERSON_RELATIONSHIP'
  - 'INCIDENT_DESCRIPTION'
  - 'INCIDENT_TIME'
  - 'NUMBER_OF_BAGS_AFFECTED'
  - 'PURPOSE_OF_VISIT'
  - 'RELEASE_DATE'
  - 'RELEASE_TIME'
  - 'TRIP_DESTINATION_COUNTRY'
  - 'WEATHER_CONDITION_AT_INCIDENT'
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
