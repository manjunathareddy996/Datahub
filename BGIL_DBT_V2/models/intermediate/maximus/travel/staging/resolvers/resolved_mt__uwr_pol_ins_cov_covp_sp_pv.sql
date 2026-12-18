{{ config(materialized='view') }}

-- RESOLVER for NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW
--
-- Carries 3 walk column(s) onto each row of stg_mt__uwr_pol_ins_cov_covp_sp_pv.
--
--   w0_policy_number         fk_join (document handle) => uwr_pol.POLICY_NUMBER
--   w1_pol_risk_id           parent chain, 3 level(s): uwr_pol_ins_cov_covp -> uwr_pol_ins_cov -> uwr_pol_ins . POL_RISK_ID
--   w2_cover_code            parent chain, 2 level(s): uwr_pol_ins_cov_covp -> uwr_pol_ins_cov . COVER_CODE
--
-- Fix (Dec 2026), same as uwr_pol_ins_cov_covp_msp_msd_prop_pv:
--   * the pivot is a view over COVER_PROPERTY_SIMPLE_PROPERTY (uwr_pol_ins_cov_covp_sp), so the pivot row's parent is
--     COVER_PROPERTY (uwr_pol_ins_cov_covp). The hop to uwr_pol_ins_cov_covp_sp is removed: it never matched, so
--     w1_pol_risk_id and w2_cover_code were NULL on every row (16-Dec PK null summary: 100% of 5,376,276 rows).
--   * every hop joins on the record-level link PARENT_RECORD_HASH -> RECORD_HASH (KEY_HASH is the node position, not
--     the record, and is not unique across documents).
--   * w1 and w2 climb the same rows (covp -> cov), so covp and cov are joined once.
--   * w0_policy_number (FOREIGN_KEY join to POLICY_DETAILS) is unchanged.
-- Left joins throughout: a pivot row whose ancestor is missing keeps its own columns and resolves the walk to NULL.


-- select
--     b.*,
--     w0_policy_number_d.policy_number as w0_policy_number,
--     w1_pol_risk_id_p3.pol_risk_id as w1_pol_risk_id,
--     w2_cover_code_p2.cover_code as w2_cover_code
-- from {{ ref('stg_mt__uwr_pol_ins_cov_covp_sp_pv') }} b
-- left join {{ ref('stg_mt__uwr_pol') }} w0_policy_number_d
--     on w0_policy_number_d.foreign_key = b.foreign_key
-- left join {{ ref('stg_mt__uwr_pol_ins_cov_covp_sp') }} w1_pol_risk_id_p0
--     on w1_pol_risk_id_p0.key_hash = b.parent_key_hash
-- left join {{ ref('stg_mt__uwr_pol_ins_cov_covp') }} w1_pol_risk_id_p1
--     on w1_pol_risk_id_p1.key_hash = w1_pol_risk_id_p0.parent_key_hash
-- left join {{ ref('stg_mt__uwr_pol_ins_cov') }} w1_pol_risk_id_p2
--     on w1_pol_risk_id_p2.key_hash = w1_pol_risk_id_p1.parent_key_hash
-- left join {{ ref('stg_mt__uwr_pol_ins') }} w1_pol_risk_id_p3
--     on w1_pol_risk_id_p3.key_hash = w1_pol_risk_id_p2.parent_key_hash
-- left join {{ ref('stg_mt__uwr_pol_ins_cov_covp_sp') }} w2_cover_code_p0
--     on w2_cover_code_p0.key_hash = b.parent_key_hash
-- left join {{ ref('stg_mt__uwr_pol_ins_cov_covp') }} w2_cover_code_p1
--     on w2_cover_code_p1.key_hash = w2_cover_code_p0.parent_key_hash
-- left join {{ ref('stg_mt__uwr_pol_ins_cov') }} w2_cover_code_p2
--     on w2_cover_code_p2.key_hash = w2_cover_code_p1.parent_key_hash
-- --------------------------------------------------------------------------------------------------------------- #}

-- NEW CODE: pivot -> COVER_PROPERTY -> COVER_DETAILS -> INSURED_DETAILS on PARENT_RECORD_HASH -> RECORD_HASH.
select
    b.*,
    w0_policy_number_d.policy_number as w0_policy_number,
    ins.pol_risk_id as w1_pol_risk_id,
    cov.cover_code as w2_cover_code
from {{ ref('stg_mt__uwr_pol_ins_cov_covp_sp_pv') }} b
left join {{ ref('stg_mt__uwr_pol') }} w0_policy_number_d
    on w0_policy_number_d.foreign_key = b.foreign_key
left join {{ ref('stg_mt__uwr_pol_ins_cov_covp') }} covp
    on covp.record_hash = b.parent_record_hash
left join {{ ref('stg_mt__uwr_pol_ins_cov') }} cov
    on cov.record_hash = covp.parent_record_hash
left join {{ ref('stg_mt__uwr_pol_ins') }} ins
    on ins.record_hash = cov.parent_record_hash
