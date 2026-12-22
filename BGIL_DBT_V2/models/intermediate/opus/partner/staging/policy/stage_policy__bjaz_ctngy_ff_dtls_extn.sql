{{ config(materialized='view') }}
-- POLICY STAGE: BJAZ_CTNGY_FF_DTLS_EXTN + the HUB_POLICY policy number for its CONTRACT_ID.
-- hub_policy_ref = OCP_POLICY_BASES.POLICY_REF (TOP_INDICATOR = 'Y') of this row's contract (res_op__policy_ref_by_contract),
-- the key HUB_POLICY is built on. NULL when the contract has no TOP_INDICATOR = 'Y' policy: the policy stg2 then gets a
-- NULL POLICY_HKEY and automate_dv drops the link row (same rule as the hub).
with src as (select * from {{ ref('stg_op__bjaz_ctngy_ff_dtls_extn') }})
, res as (select * from {{ ref('res_op__policy_ref_by_contract') }})
select
    src.*,
    res.policy_ref   as hub_policy_ref,
    res.policy_ref_n as hub_policy_ref_n
from src
left join res on res.contract_no = try_to_number(src.contract_id)
