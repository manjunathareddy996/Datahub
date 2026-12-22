{{ config(materialized='view') }}
-- RESOLVER: CONTRACT_ID -> policy number (POLICY_REF), one row per contract.
-- HUB_POLICY (Opus Partner) is keyed on upper(trim(OCP_POLICY_BASES.POLICY_REF)) where TOP_INDICATOR = 'Y'
-- (stg2_op_hub__ocp_policy_bases__policy). Opus Partner tables carry the policy only as CONTRACT_ID; this resolver
-- turns it into the hub's policy number. Same TOP_INDICATOR = 'Y' rule, so a resolved key always exists in HUB_POLICY.
-- Joined on try_to_number(contract_id) so numeric formatting differences between tables cannot break the match.
-- policy_ref_n counts distinct policy numbers per contract: when it is > 1, max(policy_ref) is taken (counted, not hidden).
select
    try_to_number(contract_id)              as contract_no,
    max(upper(trim(policy_ref)))            as policy_ref,
    count(distinct upper(trim(policy_ref))) as policy_ref_n
from {{ ref('stg_op__ocp_policy_bases') }}
where top_indicator = 'Y'
  and policy_ref is not null
  and try_to_number(contract_id) is not null
group by try_to_number(contract_id)
