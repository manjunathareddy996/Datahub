{{ config(materialized='view') }}

-- Thin wrapper over stg2_mp__pd_prop_sp_pv: renames this satellite's suffixed hashdiff to the
-- shared HASHDIFF column name so automate_dv.sat writes/reads the same column opus created.

select
    PARTY_HKEY,
    HASHDIFF_PARTY_FINANCIAL_PROFILE as HASHDIFF,
    INCOME_SOURCE,
    CHEQUE_RECEIPTING_BLOCKED_INDICATOR,
    CHEQUE_RECEIPTING_BLOCK_REASON,
    DECLAREDINCOMEAMOUNT,
    INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR,
    LOAD_DATETIME,
    RECORD_SOURCE
from {{ ref('stg2_mp__pd_prop_sp_pv') }}
