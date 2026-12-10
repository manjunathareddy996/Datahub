{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_LEGAL_PANEL_ROLE_LINE (Maximus Partner), source : multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_legal_panel_role_line; never coalesced. Multi-active key = PANELROLECODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'unpivot_aug_mp__pd_prop_sp_pv__party_legal_panel_role_line'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'PANELROLECODE'
      - 'ACADEMICQUALIFICATION'
      - 'BARASSOCIATIONNAME'
      - 'BARENROLMENTNUMBER'
      - 'COVEREDCOURTLOC'
      - 'LAWYERTYPE'
      - 'MARRIAGEANNIVERSARYDATE'
      - 'MOUSTATUS'
      - 'NOOFBRIEFS'
      - 'NOOFCOMPANIES'
      - 'NOOFCONSUMER'
      - 'NOOFJUNIOR'
      - 'NOOFMACT'
      - 'NOOFWC'
      - 'SERVICINGINSUREROFFICEADDRESS'
      - 'YEARSOFPRACTICE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (parent_bk)"
  PANELROLECODE: "PANELROLECODE"
  ACADEMICQUALIFICATION: "ACADEMICQUALIFICATION"
  BARASSOCIATIONNAME: "BARASSOCIATIONNAME"
  BARENROLMENTNUMBER: "BARENROLMENTNUMBER"
  COVEREDCOURTLOC: "COVEREDCOURTLOC"
  LAWYERTYPE: "LAWYERTYPE"
  MARRIAGEANNIVERSARYDATE: "MARRIAGEANNIVERSARYDATE"
  MOUSTATUS: "MOUSTATUS"
  NOOFBRIEFS: "NOOFBRIEFS"
  NOOFCOMPANIES: "NOOFCOMPANIES"
  NOOFCONSUMER: "NOOFCONSUMER"
  NOOFJUNIOR: "NOOFJUNIOR"
  NOOFMACT: "NOOFMACT"
  NOOFWC: "NOOFWC"
  SERVICINGINSUREROFFICEADDRESS: "SERVICINGINSUREROFFICEADDRESS"
  YEARSOFPRACTICE: "YEARSOFPRACTICE"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
