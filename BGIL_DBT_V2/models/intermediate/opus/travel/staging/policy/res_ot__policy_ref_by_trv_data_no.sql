{{ config(materialized='view') }}
-- RESOLVER: TRV_DATA_NO (internal travel record number) -> policy number (POLICY_REF), one row per TRV_DATA_NO.
-- HUB_POLICY (Opus Travel) is keyed on the policy number (OG-...). BA_TRV_DATA_POLICY_DTLS holds both columns.
-- Joined on try_to_number(trv_data_no): the column comes through as text with decimals (e.g. 3914.0000000000).
-- policy_ref_n counts distinct policy numbers per TRV_DATA_NO: when it is > 1, max(policy_ref) is taken.
select
    try_to_number(trv_data_no, 38, 10)      as trv_data_no_n,
    max(upper(trim(policy_ref)))            as policy_ref,
    count(distinct upper(trim(policy_ref))) as policy_ref_n
from {{ ref('stg_ot__ba_trv_data_policy_dtls') }}
where policy_ref is not null
  and try_to_number(trv_data_no, 38, 10) is not null
group by try_to_number(trv_data_no, 38, 10)
