{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_CONTACT_ADDRESS_LINK (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS: multi-active, so no stitch.
-- Unioned with the other sources in union_party_contact_address_link; never coalesced. Multi-active key = ADDRESS_USAGE_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_mbr_pa'
hashed_columns:
  PARTY_LOCATION_HKEY: 'PARTY_LOCATION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADDRESS_USAGE_TYPE'
      - 'PRIMARY_ADDRESS_INDICATOR'
      - 'ADDRESSUSAGETYPE'
      - 'ADDRESS_PROOF_TYPE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_LOCATION_NK: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'') || '|' || coalesce(nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''),''))"
  ADDRESS_USAGE_TYPE: "coalesce(nullif(trim(address_type), ''),'')"
  PRIMARY_ADDRESS_INDICATOR: "cast(null as varchar)"
  ADDRESSUSAGETYPE: "cast(null as varchar)"
  ADDRESS_PROOF_TYPE: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
