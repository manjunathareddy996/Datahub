{{ config(materialized='view') }}

-- RESOLVER for NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW
--
-- Carries 1 walk column(s) onto each row of stg_mt__uwr_qpd_polp_msp_imsd_inp_pv.
-- Every hop below is expanded from the SOURCE INDEX's parent pointer, not from the
-- destination's name: a named destination skips levels.
--
--   w0_policy_quote_number   climb hop, 5 real level(s): uwr_qpd_polp_msp_imsd_inp -> uwr_qpd_polp_msp_imsd_input -> uwr_qpd_polp_msp_input -> uwr_qpd_polp -> uwr_qpd . POLICY_QUOTE_NUMBER
--
-- Left joins throughout. A row whose ancestor is missing keeps its own columns and
-- resolves the walk to NULL; render_key()'s guard then drops it from the hub feed and
-- audit_mt_key_rejections counts the drop. A WRONG hop would also produce all-NULL,
-- which is why the drop is counted per hub per feeder rather than assumed to be zero.

-- select
--     b.*,
--     w0_policy_quote_number_p4.policy_quote_number as w0_policy_quote_number
-- from {{ ref('stg_mt__uwr_qpd_polp_msp_imsd_inp_pv') }} b
-- left join {{ ref('stg_mt__uwr_qpd_polp_msp_imsd_inp') }} w0_policy_quote_number_p0
--     on w0_policy_quote_number_p0.key_hash = b.parent_key_hash
-- left join {{ ref('stg_mt__uwr_qpd_polp_msp_imsd_input') }} w0_policy_quote_number_p1
--     on w0_policy_quote_number_p1.key_hash = w0_policy_quote_number_p0.parent_key_hash
-- left join {{ ref('stg_mt__uwr_qpd_polp_msp_input') }} w0_policy_quote_number_p2
--     on w0_policy_quote_number_p2.key_hash = w0_policy_quote_number_p1.parent_key_hash
-- left join {{ ref('stg_mt__uwr_qpd_polp') }} w0_policy_quote_number_p3
--     on w0_policy_quote_number_p3.key_hash = w0_policy_quote_number_p2.parent_key_hash
-- left join {{ ref('stg_mt__uwr_qpd') }} w0_policy_quote_number_p4
    -- on w0_policy_quote_number_p4.key_hash = w0_policy_quote_number_p3.parent_key_hash



select distinct
    b.*,
    w0_policy_quote_number_p4.policy_quote_number as w0_policy_quote_number
from {{ ref('stg_mt__uwr_qpd_polp_msp_imsd_inp_pv') }} b
-- left join {{ ref('stg_mt__uwr_qpd_polp_msp_imsd_inp') }} w0_policy_quote_number_p0
    -- on w0_policy_quote_number_p0.record_hash = b.parent_record_hash
left join {{ ref('stg_mt__uwr_qpd_polp_msp_imsd_input') }} w0_policy_quote_number_p1
    on w0_policy_quote_number_p1.record_hash = b.parent_record_hash
left join {{ ref('stg_mt__uwr_qpd_polp_msp_input') }} w0_policy_quote_number_p2
    on w0_policy_quote_number_p2.record_hash = w0_policy_quote_number_p1.parent_record_hash
left join {{ ref('stg_mt__uwr_qpd_polp') }} w0_policy_quote_number_p3
    on w0_policy_quote_number_p3.record_hash = w0_policy_quote_number_p2.parent_record_hash
left join {{ ref('stg_mt__uwr_qpd') }} w0_policy_quote_number_p4
    on w0_policy_quote_number_p4.record_hash = w0_policy_quote_number_p3.parent_record_hash; 