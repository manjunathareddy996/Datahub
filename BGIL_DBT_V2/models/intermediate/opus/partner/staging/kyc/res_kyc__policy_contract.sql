{{ config(materialized='view') }}
-- RESOLVER: policy number (POLICY_REF) of the TOP_INDICATOR = 'Y' policies, one row per policy number.
-- HUB_POLICY (Opus) is keyed on upper(trim(OCP_POLICY_BASES.POLICY_REF)) where TOP_INDICATOR = 'Y'
-- (stg2_op_hub__ocp_policy_bases__policy). KYC tables carry the policy as a policy number
-- (FIELD_VALUE where FIELD_TYPE like 'POLICY%'); joining here keeps only numbers that exist in HUB_POLICY,
-- so a resolved key is never an orphan. contract_id is returned for reference.
-- policy_ref is normalised upper(trim()); join it the same way.
-- contract_id_n counts distinct contracts per policy number: when it is > 1 the number maps to
-- several contracts and max(contract_id) is taken (counted, not hidden).
select
    upper(trim(policy_ref))     as policy_ref,
    max(contract_id)            as contract_id,
    count(distinct contract_id) as contract_id_n
from {{ ref('stg_op__ocp_policy_bases') }}
where top_indicator = 'Y'
  and policy_ref is not null
  and contract_id is not null
group by upper(trim(policy_ref))
