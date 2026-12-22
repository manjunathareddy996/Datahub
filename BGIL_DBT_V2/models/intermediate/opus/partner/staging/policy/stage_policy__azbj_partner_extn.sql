{{ config(materialized='view') }}
-- POLICY STAGE: AZBJ_PARTNER_EXTN + the HUB_POLICY policy number for EXISTING_POLICY_PID.
-- EXISTING_POLICY_PID is resolved as a CONTRACT_ID first (res_op__policy_ref_by_contract, TOP_INDICATOR = 'Y').
-- When it is not a contract (e.g. it already holds a policy number), the value itself is used, normalised upper(trim()).
with src as (select * from {{ ref('stg_op__azbj_partner_extn') }})
, res as (select * from {{ ref('res_op__policy_ref_by_contract') }})
select
    src.*,
    coalesce(res.policy_ref, upper(trim(src.existing_policy_pid))) as hub_policy_ref,
    res.policy_ref_n                                               as hub_policy_ref_n
from src
left join res on res.contract_no = try_to_number(src.existing_policy_pid)
