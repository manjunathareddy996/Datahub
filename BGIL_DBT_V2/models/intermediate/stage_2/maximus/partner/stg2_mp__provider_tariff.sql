{{ config(materialized='view') }}
-- stg2 for PROVIDER_TARIFF_MP: single source (BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DISCOUNT_PERCENTAGE'
      - 'EFFECTIVE_DATE'
      - 'EXPIRY_DATE'
      - 'NEGOTIATEDINDICATOR'
      - 'PACKAGE_RATE'
      - 'ROOMCATEGORY'
      - 'SERVICE_DESCRIPTION'
      - 'TARIFF_RATE'
      - 'TARIFFTIER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "bagic_employee_code"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  DISCOUNT_PERCENTAGE: "coalesce(discount_on_services, discount_percentage, early_payment_offer, msrp_less_)"
  EFFECTIVE_DATE: "(coalesce(cost_negotiation_start_date, step_down_option_for_room_rent_start_date))::timestamp_ntz"
  EXPIRY_DATE: "(coalesce(cost_negotiation_end_date, package_expiry_date, step_down_option_for_room_rent_end_date))::timestamp_ntz"
  NEGOTIATEDINDICATOR: "coalesce(cost_negotiation, special_rate_applicable, special_tariff_applicable)"
  PACKAGE_RATE: "package_rate"
  ROOMCATEGORY: "coalesce(hospital_room_master, other_room, rooms_allowed_for_step_down, type_of_room_applicable)"
  SERVICE_DESCRIPTION: "coalesce(medicine_name, service_name)"
  TARIFF_RATE: "coalesce(cd_or_photo_charges, labor_ot, labor_rate, neuro_icu_charges, parts_rate, per_visit_charges_outside_city_limit, per_visit_charges_within_city_limit, private, semi_private_room_ac, semi_private_room_non_ac, singleprivate_room_ac, singleprivate_room_non_ac, rate_per_km, service_charge, single_deluxe_room, special_rate, special_tariff, suite, triple_sharing_ac, triple_sharing_non_ac)"
  TARIFFTIER: "coalesce(bagic_package_class, package_class)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
