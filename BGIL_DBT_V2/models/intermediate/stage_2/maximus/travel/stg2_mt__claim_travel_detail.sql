{{ config(materialized='view') }}
-- stg2 for CLAIM_TRAVEL_DETAIL_MT: hashes CLAIM_HKEY and HASHDIFF on the stitched row (stitch_claim_travel_detail_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_travel_detail_mt'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
