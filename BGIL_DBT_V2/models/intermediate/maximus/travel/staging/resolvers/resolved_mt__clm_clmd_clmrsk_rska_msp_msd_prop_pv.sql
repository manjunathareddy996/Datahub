{{ config(materialized='view') }}

-- RESOLVER for NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW
--
-- Carries 1 walk column onto each row of stg_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv:
--
--   w1_policyno              fk_join (document handle) => clm_clmd.POLICYNO
--
-- Fix (Dec 2026). The old resolver (old code below) joined stg_mt__clm_clmd twice on the same condition, once per
-- walk column:
--   * w0_claimno dropped: FOREIGN_KEY is the claim number itself, consumers key the claim on foreign_key.
--   * the FOREIGN_KEY join is written once, for the policy number only. CLAIM_DETAILS has one row and one POLICYNO
--     per FOREIGN_KEY (user data check, Dec 2026), so the join does not copy rows.
-- Left join: a pivot row whose claim row is missing keeps its own columns and resolves the walk to NULL.

{# ---------------------------------------------------------------------------------------------------------------
   OLD CODE (generator walks, replaced Dec 2026), kept for reference only. It is a Jinja comment, so dbt does not
   compile it and its refs are not dependencies of this model.
     w0_claimno               fk_join (document handle) => clm_clmd.CLAIMNO
     w1_policyno              fk_join (document handle) => clm_clmd.POLICYNO

select
    b.*,
    w0_claimno_d.claimno as w0_claimno,
    w1_policyno_d.policyno as w1_policyno
from {{ ref('stg_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }} b
left join {{ ref('stg_mt__clm_clmd') }} w0_claimno_d
    on w0_claimno_d.foreign_key = b.foreign_key
left join {{ ref('stg_mt__clm_clmd') }} w1_policyno_d
    on w1_policyno_d.foreign_key = b.foreign_key
--------------------------------------------------------------------------------------------------------------- #}

-- NEW CODE: one FOREIGN_KEY join to CLAIM_DETAILS (one row per claim) for the policy number.
select
    b.*,
    clmd.policyno as w1_policyno
from {{ ref('stg_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }} b
left join {{ ref('stg_mt__clm_clmd') }} clmd
    on clmd.foreign_key = b.foreign_key
