{{ config(materialized='view') }}

-- Thin wrapper over stg2_mp__pd_prop_sp_pv: renames this satellite's suffixed hashdiff to the
-- shared HASHDIFF column name so automate_dv.sat writes/reads the same column opus created.

select
    PARTY_HKEY,
    HASHDIFF_PARTY_FRAUD_PROFILE as HASHDIFF,
    FRAUD_SUSPICION_INDICATOR,
    NEGATIVE_LIST_INDICATOR,
    NEGATIVE_LIST_REASON,
    WATCHENDDATE,
    WATCH_START_DATE::timestamp_ntz as WATCH_START_DATE,
    BLACKLISTDATE,
    FRAUDSUSPICIONENDDATE,
    FRAUD_SUSPICION_REASON,
    FRAUDSUSPICIONSTARTDATE,
    LOAD_DATETIME,
    RECORD_SOURCE
from {{ ref('stg2_mp__pd_prop_sp_pv') }}
