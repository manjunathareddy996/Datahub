{{ config(materialized='incremental') }}
-- AutomateDV sat for PROVIDER_QUALITY_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__provider_quality'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
