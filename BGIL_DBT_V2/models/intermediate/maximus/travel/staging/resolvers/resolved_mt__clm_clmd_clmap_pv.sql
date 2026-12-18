{{ config(materialized='view') }}

-- RESOLVER for NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW
--
-- Carries 1 walk column onto each row of stg_mt__clm_clmd_clmap_pv:
--
--   w1_policyno              fk_join (document handle) => clm_clmd.POLICYNO
--
-- Fix (Dec 2026). The old resolver carried 4 walks (old code below):
--   * w0_claimno (fk_join) dropped: FOREIGN_KEY is the claim number itself, consumers key the claim on foreign_key.
--   * w2_claimno / w3_policyno (climb pivot -> clmap -> clma -> clm_clmd on KEY_HASH) dropped: the climb never matched
--     (the pivot row's parent is CLAIM_ATTRIBUTE, not CLAIM_ATTRIBUTE_PROPERTIES; and KEY_HASH is the node position,
--     not the record), so both were NULL on every row. It also ends at the same CLAIM_DETAILS row as the FOREIGN_KEY
--     join. Consumers now use foreign_key for w2_claimno and w1_policyno for w3_policyno.
--   * the FOREIGN_KEY join is written once (it was written twice, for w0 and w1).
-- Data check (user, Dec 2026): CLAIM_DETAILS has one row and one POLICYNO per FOREIGN_KEY (3,976 claims), so this
-- join does not copy rows; the record-hash climb pivot -> CLAIM_ATTRIBUTE -> CLAIM_DETAILS also matched all 3,976
-- pivot rows and reaches the same row.
-- Left join: a pivot row whose claim row is missing keeps its own columns and resolves the walk to NULL.

{# ---------------------------------------------------------------------------------------------------------------
   OLD CODE (generator walks, replaced Dec 2026), kept for reference only. It is a Jinja comment, so dbt does not
   compile it and its refs are not dependencies of this model.
     w0_claimno               fk_join (document handle) => clm_clmd.CLAIMNO
     w1_policyno              fk_join (document handle) => clm_clmd.POLICYNO
     w2_claimno               climb hop, 3 real level(s): clm_clmd_clmap -> clm_clmd_clma -> clm_clmd . CLAIMNO
     w3_policyno              climb hop, 3 real level(s): clm_clmd_clmap -> clm_clmd_clma -> clm_clmd . POLICYNO

select
    b.*,
    w0_claimno_d.claimno as w0_claimno,
    w1_policyno_d.policyno as w1_policyno,
    w2_claimno_p2.claimno as w2_claimno,
    w3_policyno_p2.policyno as w3_policyno
from {{ ref('stg_mt__clm_clmd_clmap_pv') }} b
left join {{ ref('stg_mt__clm_clmd') }} w0_claimno_d
    on w0_claimno_d.foreign_key = b.foreign_key
left join {{ ref('stg_mt__clm_clmd') }} w1_policyno_d
    on w1_policyno_d.foreign_key = b.foreign_key
left join {{ ref('stg_mt__clm_clmd_clmap') }} w2_claimno_p0
    on w2_claimno_p0.key_hash = b.parent_key_hash
left join {{ ref('stg_mt__clm_clmd_clma') }} w2_claimno_p1
    on w2_claimno_p1.key_hash = w2_claimno_p0.parent_key_hash
left join {{ ref('stg_mt__clm_clmd') }} w2_claimno_p2
    on w2_claimno_p2.key_hash = w2_claimno_p1.parent_key_hash
left join {{ ref('stg_mt__clm_clmd_clmap') }} w3_policyno_p0
    on w3_policyno_p0.key_hash = b.parent_key_hash
left join {{ ref('stg_mt__clm_clmd_clma') }} w3_policyno_p1
    on w3_policyno_p1.key_hash = w3_policyno_p0.parent_key_hash
left join {{ ref('stg_mt__clm_clmd') }} w3_policyno_p2
    on w3_policyno_p2.key_hash = w3_policyno_p1.parent_key_hash
--------------------------------------------------------------------------------------------------------------- #}

-- NEW CODE: one FOREIGN_KEY join to CLAIM_DETAILS (one row per claim) for the policy number.
select
    b.*,
    clmd.policyno as w1_policyno
from {{ ref('stg_mt__clm_clmd_clmap_pv') }} b
left join {{ ref('stg_mt__clm_clmd') }} clmd
    on clmd.foreign_key = b.foreign_key
