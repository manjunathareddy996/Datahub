{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_CONTACT_ADDRESS_LINK (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_contact_address_link; never coalesced. Multi-active key = ADDRESS_USAGE_TYPE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv'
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
  PARTY_NK: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'') || '|' || coalesce(nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''),''))"
  ADDRESS_USAGE_TYPE_CK: "coalesce(nullif(trim(current_permanent_overseas_address_type), ''),'')"
  SAME_AS_CORRESPONDENCE_ADDRESS_INDICATOR: "flag_indicating_if_current_permanent_overseas_address_is_same_as_correspondence_local_address"
  ADDRESS_PROOF_EFFECTIVE_DATE: "address_proof_effective_date"
  SAME_AS_POLICY_ADDRESS_INDICATOR: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
