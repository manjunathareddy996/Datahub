{{ config(materialized='view') }}

-- RESOLVER for NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS
--
-- Carries 2 walk column(s) onto each row of stg_mt__uwr_pol_ins_cov.
-- Every hop below is expanded from the SOURCE INDEX's parent pointer, not from the
-- destination's name: a named destination skips levels.
--
--   w0_policy_number         fk_join (document handle) => uwr_pol.POLICY_NUMBER
--   w1_pol_risk_id           climb hop, 1 real level(s): uwr_pol_ins . POL_RISK_ID
--
-- Left joins throughout. A row whose ancestor is missing keeps its own columns and
-- resolves the walk to NULL; render_key()'s guard then drops it from the hub feed and
-- audit_mt_key_rejections counts the drop. A WRONG hop would also produce all-NULL,
-- which is why the drop is counted per hub per feeder rather than assumed to be zero.
--
-- 1 hop(s) here join on FOREIGN_KEY, the document handle (BD1). The round-trip to
-- the root business number is UNPROVEN -- 00_tables_index.json carries
-- sample_data_available=false -- so audit_mt_fk_roundtrip counts distinct root
-- business numbers per FOREIGN_KEY value; any count above 1 falsifies it before any
-- load (open item P6-FK-ROUNDTRIP).

-- old code

-- select
--     b.*,
--     w0_policy_number_d.policy_number as w0_policy_number,
--     w1_pol_risk_id_p0.pol_risk_id as w1_pol_risk_id
-- from {{ ref('stg_mt__uwr_pol_ins_cov') }} b
-- left join {{ ref('stg_mt__uwr_pol') }} w0_policy_number_d
--     on w0_policy_number_d.foreign_key = b.foreign_key
-- left join {{ ref('stg_mt__uwr_pol_ins') }} w1_pol_risk_id_p0
--     on w1_pol_risk_id_p0.key_hash = b.parent_key_hash

-- new code

select
    b.*,
    w0_policy_number_d.policy_number as w0_policy_number,
    w1_pol_risk_id_p0.pol_risk_id as w1_pol_risk_id
from {{ ref('stg_mt__uwr_pol_ins_cov') }} b
left join {{ ref('stg_mt__uwr_pol') }} w0_policy_number_d
    on w0_policy_number_d.foreign_key = b.foreign_key
left join {{ ref('stg_mt__uwr_pol_ins') }} w1_pol_risk_id_p0
    on w1_pol_risk_id_p0.record_hash = b.parent_record_hash
