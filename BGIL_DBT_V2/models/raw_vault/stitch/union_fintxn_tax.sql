{{ config(materialized='view') }}
-- FEED for the merged SAT_FINTXN_TAX (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (TAX_TYPE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       OPUS    = stg2_ot__fintxn_tax__ba_trv_data_policy_dtls, stg2_ot__fintxn_tax__ba_trv_data_policy_dtls_2, stg2_ot__fintxn_tax__bjaz_trv_loader_log_table
--       MAXIMUS = stg2_mt__fintxn_tax__clm_clmd_clmpay_payp_pv, stg2_mt__fintxn_tax__clm_clmd_clmrsk_rska_msp_msd_prop_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * FINANCIAL_TRANSACTION_SYSTEM_HKEY = hash(FINANCIAL_TRANSACTION_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     FINANCIAL_TRANSACTION_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        FINANCIAL_TRANSACTION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        TAX_TYPE,
        CESS_AMOUNT,
        SERVICE_TAX_AMOUNT,
        CGST_AMOUNT,
        CGST_RATE,
        IGST_AMOUNT,
        IGST_RATE,
        PLACE_OF_SUPPLY,
        SGST_AMOUNT,
        SGST_RATE,
        TAX_APPLICABLE_INDICATOR,
        TAX_INVOICE_DATE,
        TAX_INVOICE_NUMBER,
        TAX_RATE,
        TDS_AMOUNT,
        TDS_RATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__fintxn_tax__ba_trv_data_policy_dtls') }}
    where FINANCIAL_TRANSACTION_HKEY is not null
    union all
    select
        FINANCIAL_TRANSACTION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        TAX_TYPE,
        CESS_AMOUNT,
        SERVICE_TAX_AMOUNT,
        CGST_AMOUNT,
        CGST_RATE,
        IGST_AMOUNT,
        IGST_RATE,
        PLACE_OF_SUPPLY,
        SGST_AMOUNT,
        SGST_RATE,
        TAX_APPLICABLE_INDICATOR,
        TAX_INVOICE_DATE,
        TAX_INVOICE_NUMBER,
        TAX_RATE,
        TDS_AMOUNT,
        TDS_RATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__fintxn_tax__ba_trv_data_policy_dtls_2') }}
    where FINANCIAL_TRANSACTION_HKEY is not null
    union all
    select
        FINANCIAL_TRANSACTION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        TAX_TYPE,
        CESS_AMOUNT,
        SERVICE_TAX_AMOUNT,
        CGST_AMOUNT,
        CGST_RATE,
        IGST_AMOUNT,
        IGST_RATE,
        PLACE_OF_SUPPLY,
        SGST_AMOUNT,
        SGST_RATE,
        TAX_APPLICABLE_INDICATOR,
        TAX_INVOICE_DATE,
        TAX_INVOICE_NUMBER,
        TAX_RATE,
        TDS_AMOUNT,
        TDS_RATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__fintxn_tax__bjaz_trv_loader_log_table') }}
    where FINANCIAL_TRANSACTION_HKEY is not null
    union all
    select
        FINANCIAL_TRANSACTION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        TAX_TYPE,
        CESS_AMOUNT,
        SERVICE_TAX_AMOUNT,
        CGST_AMOUNT,
        CGST_RATE,
        IGST_AMOUNT,
        IGST_RATE,
        PLACE_OF_SUPPLY,
        SGST_AMOUNT,
        SGST_RATE,
        TAX_APPLICABLE_INDICATOR,
        TAX_INVOICE_DATE,
        TAX_INVOICE_NUMBER,
        TAX_RATE,
        TDS_AMOUNT,
        TDS_RATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__fintxn_tax__clm_clmd_clmpay_payp_pv') }}
    where FINANCIAL_TRANSACTION_HKEY is not null
    union all
    select
        FINANCIAL_TRANSACTION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        TAX_TYPE,
        CESS_AMOUNT,
        SERVICE_TAX_AMOUNT,
        CGST_AMOUNT,
        CGST_RATE,
        IGST_AMOUNT,
        IGST_RATE,
        PLACE_OF_SUPPLY,
        SGST_AMOUNT,
        SGST_RATE,
        TAX_APPLICABLE_INDICATOR,
        TAX_INVOICE_DATE,
        TAX_INVOICE_NUMBER,
        TAX_RATE,
        TDS_AMOUNT,
        TDS_RATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__fintxn_tax__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
    where FINANCIAL_TRANSACTION_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['FINANCIAL_TRANSACTION_HKEY', 'SOURCE_SYSTEM'], alias='FINANCIAL_TRANSACTION_SYSTEM_HKEY') }},
    FINANCIAL_TRANSACTION_HKEY,
    SOURCE_SYSTEM,
    TAX_TYPE,
    CESS_AMOUNT,
    SERVICE_TAX_AMOUNT,
    CGST_AMOUNT,
    CGST_RATE,
    IGST_AMOUNT,
    IGST_RATE,
    PLACE_OF_SUPPLY,
    SGST_AMOUNT,
    SGST_RATE,
    TAX_APPLICABLE_INDICATOR,
    TAX_INVOICE_DATE,
    TAX_INVOICE_NUMBER,
    TAX_RATE,
    TDS_AMOUNT,
    TDS_RATE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by FINANCIAL_TRANSACTION_HKEY, SOURCE_SYSTEM, TAX_TYPE
    order by LOAD_DATETIME desc
) = 1
