{{ config(materialized='view') }}
-- POLICY STAGE: BJAZ_TRV_RIDER_DTLS + the HUB_POLICY policy number for its TRV_DATA_NO.
-- The rider table has no policy number; it is looked up from BA_TRV_DATA_POLICY_DTLS (res_ot__policy_ref_by_trv_data_no).
-- hub_policy_ref is NULL when the TRV_DATA_NO has no policy: the policy stg2 then drops the link row.
with src as (select * from {{ ref('stg_ot__bjaz_trv_rider_dtls') }})
, res as (select * from {{ ref('res_ot__policy_ref_by_trv_data_no') }})
select
    src.*,
    res.policy_ref   as hub_policy_ref,
    res.policy_ref_n as hub_policy_ref_n
from src
left join res on res.trv_data_no_n = try_to_number(src.trv_data_no, 38, 10)
