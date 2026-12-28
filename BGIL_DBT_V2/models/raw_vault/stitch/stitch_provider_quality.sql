{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_PROVIDER_QUALITY, PARTY grain, one row per PARTY_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       MAXIMUS = sat_provider_quality_maxi_prtnr
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. PARTY_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = [
    'ASSESSMENTERRORDESCRIPTION',
    'ASSESSMENTREPORTQUALITYSCORE',
    'AVERAGECLAIMAMOUNT',
    'AVERAGELENGTHOFSTAYMEDICALCASES',
    'AVERAGELENGTHOFSTAYSURGICALCASES',
    'AVERAGE_ADMISSION_TIME',
    'AVERAGE_DISCHARGE_TIME',
    'BED_OCCUPANCY_RATE',
    'CERTIFICATIONNUMBER',
    'CERTIFICATIONTYPE',
    'CITYSCORE',
    'CLAIMVOLUME',
    'CSECTIONRATE',
    'DISCOUNTSCORE',
    'DISCREPANCYNOTED',
    'EMPANELMENTRECOMMENDATION',
    'EVALUATIONLOGINFORMATION',
    'EVALUATIONRECOMMENDATION',
    'EVALUATIONREPORTREFERENCE',
    'ILMREVIEWFEEDBACK',
    'ILMREVIEWREMARKS',
    'MEDICALRECORDSCODINGPROCEDURE',
    'MONTHLYCASEVOLUMEOTHERINDUSTRYDEDICATED',
    'MONTHLYCASEVOLUMEOTHERINDUSTRYTOTAL',
    'MONTHLYCASEVOLUMEOTHERINSURERDEDICATED',
    'MONTHLYCASEVOLUMEOTHERINSURERTOTAL',
    'PROACTIVEDECISIONMAKINGSCORE',
    'PROVIDERGRADE',
    'PROVIDERQUALIFIER',
    'QRSEVALUATIONDATE',
    'QRSSTATUS',
    'QRSTYPE',
    'QUALITYCHECKSTAFFCOUNTDEDICATED',
    'QUALITYCHECKSTAFFCOUNTTOTAL',
    'QUALITY_RATING',
    'REGIONALCOORDINATORREMARK',
    'REGULARMEDICALAUDITINDICATOR',
    'REPAIRERCONDUCTFEEDBACK',
    'SITEVISITCONDUCTEDBY',
    'SITEVISITCONDUCTEDINDICATOR',
    'SITEVISITDATE'
] -%}
{%- set ts_columns = ['QRSEVALUATIONDATE', 'SITEVISITDATE'] -%}
{%- set date_columns = [] -%}
{%- set sources = [
    {'model': 'sat_provider_quality_maxi_prtnr', 'system': 'MAXIMUS', 'columns': ['AVERAGECLAIMAMOUNT', 'CLAIMVOLUME', 'QUALITY_RATING', 'ASSESSMENTERRORDESCRIPTION', 'ASSESSMENTREPORTQUALITYSCORE', 'AVERAGE_ADMISSION_TIME', 'AVERAGE_DISCHARGE_TIME', 'AVERAGELENGTHOFSTAYMEDICALCASES', 'AVERAGELENGTHOFSTAYSURGICALCASES', 'BED_OCCUPANCY_RATE', 'CERTIFICATIONNUMBER', 'CERTIFICATIONTYPE', 'CITYSCORE', 'CSECTIONRATE', 'DISCOUNTSCORE', 'DISCREPANCYNOTED', 'EMPANELMENTRECOMMENDATION', 'EVALUATIONLOGINFORMATION', 'EVALUATIONRECOMMENDATION', 'EVALUATIONREPORTREFERENCE', 'ILMREVIEWFEEDBACK', 'ILMREVIEWREMARKS', 'MEDICALRECORDSCODINGPROCEDURE', 'MONTHLYCASEVOLUMEOTHERINDUSTRYDEDICATED', 'MONTHLYCASEVOLUMEOTHERINDUSTRYTOTAL', 'MONTHLYCASEVOLUMEOTHERINSURERDEDICATED', 'MONTHLYCASEVOLUMEOTHERINSURERTOTAL', 'PROACTIVEDECISIONMAKINGSCORE', 'PROVIDERGRADE', 'PROVIDERQUALIFIER', 'QRSEVALUATIONDATE', 'QRSSTATUS', 'QRSTYPE', 'QUALITYCHECKSTAFFCOUNTDEDICATED', 'QUALITYCHECKSTAFFCOUNTTOTAL', 'REGIONALCOORDINATORREMARK', 'REGULARMEDICALAUDITINDICATOR', 'REPAIRERCONDUCTFEEDBACK', 'SITEVISITCONDUCTEDBY', 'SITEVISITCONDUCTEDINDICATOR', 'SITEVISITDATE']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        PARTY_HKEY,
        '{{ s.system }}' as SOURCE_SYSTEM,
        {%- for c in payload %}
        {%- if c in s.columns %}
        {{ c }},
        {%- else %}
        cast(null as varchar) as {{ c }},
        {%- endif %}
        {%- endfor %}
        LOAD_DATETIME,
        {{ loop.index }} as SOURCE_RANK
    from {{ ref(s.model) }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
),
{%- endfor %}
unioned as (
    {%- for s in sources %}
    select * from src_{{ loop.index }}
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
stitched as (
    select
        PARTY_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {%- if c in date_columns %}
    ({{ parse_ts(c) }})::date as {{ c }},
    {%- elif c in ts_columns %}
    {{ parse_ts(c) }} as {{ c }},
    {%- else %}
    {{ c }},
    {%- endif %}
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
