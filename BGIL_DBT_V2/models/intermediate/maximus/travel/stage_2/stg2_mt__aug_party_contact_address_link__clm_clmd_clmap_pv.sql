{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_CONTACT_ADDRESS_LINK (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_contact_address_link; never coalesced. Multi-active key = ADDRESS_USAGE_TYPE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADDRESS_USAGE_TYPE_CK'
      - 'SAME_AS_CORRESPONDENCE_ADDRESS_INDICATOR'
      - 'ADDRESS_PROOF_EFFECTIVE_DATE'
      - 'SAME_AS_POLICY_ADDRESS_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),''),'') || '|' || coalesce(nullif(trim(case when coalesce(nullif(trim(correspondence_address),''), nullif(trim(area),''), nullif(trim(city),''), nullif(trim(state),''), nullif(trim(pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_address), ''), '') || '|' || coalesce(nullif(trim(area), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(pin_code), ''), '')), '||||')), '[[:space:]]+', ' '))) end),''),''))"
  ADDRESS_USAGE_TYPE_CK: "'CORRESPONDENCE'"
  SAME_AS_CORRESPONDENCE_ADDRESS_INDICATOR: "cast(null as varchar)"
  ADDRESS_PROOF_EFFECTIVE_DATE: "cast(null as varchar)"
  SAME_AS_POLICY_ADDRESS_INDICATOR: "is_the_correspondence_address_is_same_as_mentioned_on_policy"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
