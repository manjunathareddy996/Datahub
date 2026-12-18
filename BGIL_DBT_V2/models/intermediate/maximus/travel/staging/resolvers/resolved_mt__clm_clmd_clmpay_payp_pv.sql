{{ config(materialized='view') }}

-- RESOLVER for NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW
--
-- Carries 2 walk column(s) onto each row of stg_mt__clm_clmd_clmpay_payp_pv.
--
--   w1_claimpaymentid        parent hop, 1 level: clm_clmd_clmpay . CLAIMPAYMENTID
--   w2_payreservetypre       parent hop, 1 level: clm_clmd_clmpay . PAYRESERVETYPRE
--
-- RCA (Dec 2026), same fault as uwr_pol_ins_cov_covp_msp_msd_prop_pv:
--   * the pivot row's parent is the CLAIM_PAYMENT row (clm_clmd_clmpay), not the PAYMENTPROPERTY row it is pivoted
--     from. The old walk went b.parent_key_hash -> payp.key_hash -> payp.parent_key_hash -> clmpay.key_hash; its first
--     hop never matched, so w1_claimpaymentid was NULL on every row (16-Dec PK null summary: 325 of 325 rows).
--   * KEY_HASH is the node position, not the record (not unique across documents), so the hop joins on the
--     record-level link PARENT_RECORD_HASH -> RECORD_HASH. Both walk columns come from that one CLAIM_PAYMENT row.
--   * no claim number walk (was w0_claimno from stg_mt__clm_clmd on foreign_key): FOREIGN_KEY is the claim number
--     itself, so the consumers key the claim on foreign_key.
-- Left join: a pivot row whose payment row is missing keeps its own columns and resolves the walk to NULL.

{# ---------------------------------------------------------------------------------------------------------------
   OLD CODE (generator walk, replaced Dec 2026), kept for reference only. It is a Jinja comment, so dbt does not
   compile it and its refs are not dependencies of this model.
     w0_claimno               fk_join (document handle) => clm_clmd.CLAIMNO
     w1_claimpaymentid        climb hop, 2 real level(s): clm_clmd_clmpay_payp -> clm_clmd_clmpay . CLAIMPAYMENTID
     w2_payreservetypre       climb hop, 2 real level(s): clm_clmd_clmpay_payp -> clm_clmd_clmpay . PAYRESERVETYPRE

select
    b.*,
    w0_claimno_d.claimno as w0_claimno,
    w1_claimpaymentid_p1.claimpaymentid as w1_claimpaymentid,
    w2_payreservetypre_p1.payreservetypre as w2_payreservetypre
from {{ ref('stg_mt__clm_clmd_clmpay_payp_pv') }} b
left join {{ ref('stg_mt__clm_clmd') }} w0_claimno_d
    on w0_claimno_d.foreign_key = b.foreign_key
left join {{ ref('stg_mt__clm_clmd_clmpay_payp') }} w1_claimpaymentid_p0
    on w1_claimpaymentid_p0.key_hash = b.parent_key_hash
left join {{ ref('stg_mt__clm_clmd_clmpay') }} w1_claimpaymentid_p1
    on w1_claimpaymentid_p1.key_hash = w1_claimpaymentid_p0.parent_key_hash
left join {{ ref('stg_mt__clm_clmd_clmpay_payp') }} w2_payreservetypre_p0
    on w2_payreservetypre_p0.key_hash = b.parent_key_hash
left join {{ ref('stg_mt__clm_clmd_clmpay') }} w2_payreservetypre_p1
    on w2_payreservetypre_p1.key_hash = w2_payreservetypre_p0.parent_key_hash
--------------------------------------------------------------------------------------------------------------- #}

-- NEW CODE: one hop from the pivot row to its CLAIM_PAYMENT parent on PARENT_RECORD_HASH -> RECORD_HASH.
select
    b.*,
    clmpay.claimpaymentid as w1_claimpaymentid,
    clmpay.payreservetypre as w2_payreservetypre
from {{ ref('stg_mt__clm_clmd_clmpay_payp_pv') }} b
left join {{ ref('stg_mt__clm_clmd_clmpay') }} clmpay
    on clmpay.record_hash = b.parent_record_hash
