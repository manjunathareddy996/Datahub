{{ config(materialized='incremental') }}

-- MAXIMUS PARTNER sat() for SAT_PROVIDER_TARIFF.
-- Writes the SAME physical table as partner_dv_dbt's model of the same name: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY Maximus's sources and only the
-- payload Maximus populates, which is what removes any need to back-patch the other project.
-- Shared table (OPUS + MAXIMUS partner): uses custom sat_multi_source instead of automate_dv.sat.
-- MERGED: includes the former SAT_AUG_PROVIDER_TARIFF payload (DELAYEDSUBMISSIONDISCOUNTAPPLICABLEINDICATOR, DISCOUNTANDLOADINGTERMS, DISCOUNTTYPE, FLATRATEBASISINDICATOR, HOSPITALSPECIFICBILLITEMCODE, NEGOTIATIONENDDATE, NEGOTIATIONREMARKS, NEGOTIATIONSTARTDATE, PACKAGEACCEPTANCEDATE, PACKAGETYPE, STEPDOWNAPPLICABLEINDICATOR, SURCHARGEPERCENTAGE, TARIFFDOCUMENTREFERENCE, TARIFFDOCUMENTSAVAILABLEINDICATOR, TARIFFLINEREMARKS, TARIFFMASTERUPLOADEDINDICATOR, TARIFFSTANDARDISEDINDICATOR).
{%- set yaml_metadata -%}
source_model:
  - 'satfeed_mp_sat__provider_tariff'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'DISCOUNT_PERCENTAGE'
  - 'EFFECTIVE_DATE'
  - 'EXPIRY_DATE'
  - 'NEGOTIATEDINDICATOR'
  - 'PACKAGE_RATE'
  - 'ROOMCATEGORY'
  - 'SERVICE_DESCRIPTION'
  - 'TARIFF_RATE'
  - 'TARIFFTIER'
  - 'DELAYEDSUBMISSIONDISCOUNTAPPLICABLEINDICATOR'
  - 'DISCOUNTANDLOADINGTERMS'
  - 'DISCOUNTTYPE'
  - 'FLATRATEBASISINDICATOR'
  - 'HOSPITALSPECIFICBILLITEMCODE'
  - 'NEGOTIATIONENDDATE'
  - 'NEGOTIATIONREMARKS'
  - 'NEGOTIATIONSTARTDATE'
  - 'PACKAGEACCEPTANCEDATE'
  - 'PACKAGETYPE'
  - 'STEPDOWNAPPLICABLEINDICATOR'
  - 'SURCHARGEPERCENTAGE'
  - 'TARIFFDOCUMENTREFERENCE'
  - 'TARIFFDOCUMENTSAVAILABLEINDICATOR'
  - 'TARIFFLINEREMARKS'
  - 'TARIFFMASTERUPLOADEDINDICATOR'
  - 'TARIFFSTANDARDISEDINDICATOR'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  satfeed_mp_sat__provider_tariff: 'MAXIMUS_PARTNER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'satfeed_mp_sat__provider_tariff': ['DISCOUNT_PERCENTAGE', 'EFFECTIVE_DATE', 'EXPIRY_DATE', 'NEGOTIATEDINDICATOR', 'PACKAGE_RATE', 'ROOMCATEGORY', 'SERVICE_DESCRIPTION', 'TARIFF_RATE', 'TARIFFTIER', 'DELAYEDSUBMISSIONDISCOUNTAPPLICABLEINDICATOR', 'DISCOUNTANDLOADINGTERMS', 'DISCOUNTTYPE', 'FLATRATEBASISINDICATOR', 'HOSPITALSPECIFICBILLITEMCODE', 'NEGOTIATIONENDDATE', 'NEGOTIATIONREMARKS', 'NEGOTIATIONSTARTDATE', 'PACKAGEACCEPTANCEDATE', 'PACKAGETYPE', 'STEPDOWNAPPLICABLEINDICATOR', 'SURCHARGEPERCENTAGE', 'TARIFFDOCUMENTREFERENCE', 'TARIFFDOCUMENTSAVAILABLEINDICATOR', 'TARIFFLINEREMARKS', 'TARIFFMASTERUPLOADEDINDICATOR', 'TARIFFSTANDARDISEDINDICATOR']
                    }) }}
