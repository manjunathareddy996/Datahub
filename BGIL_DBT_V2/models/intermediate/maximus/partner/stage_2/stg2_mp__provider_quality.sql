{{ config(materialized='view') }}
-- stg2 for PROVIDER_QUALITY_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_provider_quality_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_provider_quality_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AVERAGECLAIMAMOUNT'
      - 'CLAIMVOLUME'
      - 'QUALITY_RATING'
      - 'ASSESSMENTERRORDESCRIPTION'
      - 'ASSESSMENTREPORTQUALITYSCORE'
      - 'AVERAGE_ADMISSION_TIME'
      - 'AVERAGE_DISCHARGE_TIME'
      - 'AVERAGELENGTHOFSTAYMEDICALCASES'
      - 'AVERAGELENGTHOFSTAYSURGICALCASES'
      - 'BED_OCCUPANCY_RATE'
      - 'CERTIFICATIONNUMBER'
      - 'CERTIFICATIONTYPE'
      - 'CITYSCORE'
      - 'CSECTIONRATE'
      - 'DISCOUNTSCORE'
      - 'DISCREPANCYNOTED'
      - 'EMPANELMENTRECOMMENDATION'
      - 'EVALUATIONLOGINFORMATION'
      - 'EVALUATIONRECOMMENDATION'
      - 'EVALUATIONREPORTREFERENCE'
      - 'ILMREVIEWFEEDBACK'
      - 'ILMREVIEWREMARKS'
      - 'MEDICALRECORDSCODINGPROCEDURE'
      - 'MONTHLYCASEVOLUMEOTHERINDUSTRYDEDICATED'
      - 'MONTHLYCASEVOLUMEOTHERINDUSTRYTOTAL'
      - 'MONTHLYCASEVOLUMEOTHERINSURERDEDICATED'
      - 'MONTHLYCASEVOLUMEOTHERINSURERTOTAL'
      - 'PROACTIVEDECISIONMAKINGSCORE'
      - 'PROVIDERGRADE'
      - 'PROVIDERQUALIFIER'
      - 'QRSEVALUATIONDATE'
      - 'QRSSTATUS'
      - 'QRSTYPE'
      - 'QUALITYCHECKSTAFFCOUNTDEDICATED'
      - 'QUALITYCHECKSTAFFCOUNTTOTAL'
      - 'REGIONALCOORDINATORREMARK'
      - 'REGULARMEDICALAUDITINDICATOR'
      - 'REPAIRERCONDUCTFEEDBACK'
      - 'SITEVISITCONDUCTEDBY'
      - 'SITEVISITCONDUCTEDINDICATOR'
      - 'SITEVISITDATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
