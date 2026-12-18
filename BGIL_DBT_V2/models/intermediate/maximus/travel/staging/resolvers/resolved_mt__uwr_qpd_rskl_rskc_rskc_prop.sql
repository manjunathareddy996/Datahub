{{ config(materialized='view') }}

-- RESOLVER for NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY
--
-- Carries 1 walk column(s) onto each row of stg_mt__uwr_qpd_rskl_rskc_rskc_prop.
-- Every hop below is expanded from the SOURCE INDEX's parent pointer, not from the
-- destination's name: a named destination skips levels.
--
--   w0_policy_quote_number   climb hop, 3 real level(s): uwr_qpd_rskl_rskc -> uwr_qpd_rskl -> uwr_qpd . POLICY_QUOTE_NUMBER
--
-- Left joins throughout. A row whose ancestor is missing keeps its own columns and
-- resolves the walk to NULL; render_key()'s guard then drops it from the hub feed and
-- audit_mt_key_rejections counts the drop. A WRONG hop would also produce all-NULL,
-- which is why the drop is counted per hub per feeder rather than assumed to be zero.

-- old code

-- select
--     b.*,
--     w0_policy_quote_number_p2.policy_quote_number as w0_policy_quote_number
-- from {{ ref('stg_mt__uwr_qpd_rskl_rskc_rskc_prop') }} b
-- left join {{ ref('stg_mt__uwr_qpd_rskl_rskc') }} w0_policy_quote_number_p0
--     on w0_policy_quote_number_p0.key_hash = b.parent_key_hash
-- left join {{ ref('stg_mt__uwr_qpd_rskl') }} w0_policy_quote_number_p1
--     on w0_policy_quote_number_p1.key_hash = w0_policy_quote_number_p0.parent_key_hash
-- left join {{ ref('stg_mt__uwr_qpd') }} w0_policy_quote_number_p2
--     on w0_policy_quote_number_p2.key_hash = w0_policy_quote_number_p1.parent_key_hash

-- new code

select
    b.*,
    w0_policy_quote_number_p2.policy_quote_number as w0_policy_quote_number
from {{ ref('stg_mt__uwr_qpd_rskl_rskc_rskc_prop') }} b
left join {{ ref('stg_mt__uwr_qpd_rskl_rskc') }} w0_policy_quote_number_p0
    on w0_policy_quote_number_p0.record_hash = b.parent_record_hash
left join {{ ref('stg_mt__uwr_qpd_rskl') }} w0_policy_quote_number_p1
    on w0_policy_quote_number_p1.record_hash = w0_policy_quote_number_p0.parent_record_hash
left join {{ ref('stg_mt__uwr_qpd') }} w0_policy_quote_number_p2
    on w0_policy_quote_number_p2.record_hash = w0_policy_quote_number_p1.parent_record_hash

