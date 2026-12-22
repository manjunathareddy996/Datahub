{{ config(materialized='view') }}
-- KYC POLICY STAGE: BJAZ_T_KYC_POI_DOCUMENT + the HUB_POLICY contract for its policy number.
-- A row carries a policy only when FIELD_TYPE like 'POLICY%'; FIELD_VALUE is then the policy number.
-- That number is resolved to OCP_POLICY_BASES.CONTRACT_ID (TOP_INDICATOR = 'Y') by res_kyc__policy_contract,
-- the key HUB_POLICY is built on. contract_id is NULL when the row has no policy or the number does not
-- resolve; the policy stg2 then gets a NULL POLICY_HKEY and automate_dv drops the link row.
with src as (select * from {{ ref('stg_op__bjaz_t_kyc_poi_document') }})
, res as (select * from {{ ref('res_kyc__policy_contract') }})
select
    src.*,
    res.contract_id,
    res.contract_id_n
from src
left join res
  on upper(trim(src.field_type)) like 'POLICY%'
 and res.policy_ref = upper(trim(src.field_value))
