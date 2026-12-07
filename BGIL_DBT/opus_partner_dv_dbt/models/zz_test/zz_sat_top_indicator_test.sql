{#- TEMPORARY sample to test set_top_indicator. Delete this file after testing.
    Simulates an incremental satellite: each run inserts only the rows of the batch given by --vars.
    Run 1: dbt run -s zz_sat_top_indicator_test --full-refresh --vars '{test_batch: 1}'
    Run 2: dbt run -s zz_sat_top_indicator_test --vars '{test_batch: 2}'  -#}
{{ config(
    materialized='incremental',
    incremental_strategy='append',
    post_hook="{{ set_top_indicator('PARTY_HKEY', by_lob=true) }}"
) }}
{%- set batch = var('test_batch', 1) -%}
select PARTY_HKEY, PHONE, HASHDIFF, LOAD_DATETIME::timestamp_ntz as LOAD_DATETIME, RECORD_SOURCE
from (
    select * from values
        ('P1','111','h1','2025-01-01','OPUS_PARTNER_T1', 1),
        ('P1','222','h2','2025-02-01','OPUS_PARTNER_T1', 1),
        ('P2','999','h9','2025-01-15','OPUS_PARTNER_T1', 1),
        ('P2','888','h8','2025-01-20','MAXIMUS_TRAVEL_T2', 1),
        ('P1','333','h3','2025-03-01','OPUS_PARTNER_T1', 2),
        ('P3','777','h7','2025-03-01','OPUS_PARTNER_T1', 2)
    as v(PARTY_HKEY, PHONE, HASHDIFF, LOAD_DATETIME, RECORD_SOURCE, BATCH)
)
where BATCH = {{ batch }}
