{{ config(materialized='view') }}

-- Thin wrapper over stg2_mp__pd_prop_sp_pv: renames this satellite's suffixed hashdiff to the
-- shared HASHDIFF column name so automate_dv.sat writes/reads the same column opus created.

select
    PARTY_HKEY,
    HASHDIFF_LNK_ROLE_NOMINEE_BENEFICIARY as HASHDIFF,
    RELATIONSHIP_TO_INSURED,
    NOMINEEDETAIL,
    RELATEDPARTYRELATIONSHIPTYPE,
    RELATIONSHIPOTHERDETAIL,
    LOAD_DATETIME,
    RECORD_SOURCE
from {{ ref('stg2_mp__pd_prop_sp_pv') }}
