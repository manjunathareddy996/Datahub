{{ config(materialized='incremental') }}
-- LNK_PARTY_ROLE: one merged link for the role sats keyed on PARTY_ROLE_HKEY (sat_lnk_role_investigator, sat_lnk_role_employee,
-- sat_aug_lnk_role_provider). Path from a role sat to the hub: sat.PARTY_ROLE_HKEY -> this link -> PARTY_HKEY -> HUB_PARTY.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_party_role feeds): maximus_partner (stg2_mp__pd_prop_sp_pv), maximus_travel (PROPOSER leg).
-- Not carried over from the old builds: the other maximus_travel legs (nominee, relationship manager, policyholder, insured member)
-- and PARTY_ROLE_ROLE, because no V2 sat is keyed on those role keys.
-- RECORD_SOURCE = 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_mp_lnk__pd_prop_sp_pv__party_role'
  - 'stg2_mt_lnk__uwr_pol_prp_pp_sp_pv__party_role'
src_pk: 'PARTY_ROLE_HKEY'
src_fk:
  - 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.link(src_pk=metadata_dict['src_pk'],
                     src_fk=metadata_dict['src_fk'],
                     src_extra_columns=metadata_dict['src_extra_columns'],
                     src_ldts=metadata_dict['src_ldts'],
                     src_source=metadata_dict['src_source'],
                     source_model=metadata_dict['source_model']) }}
