{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_QUOTE_RATING, QUOTE grain, one row per QUOTE_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per QUOTE_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       MAXIMUS = sat_quote_rating_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. QUOTE_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{%- set payload = [
    'ADDITIONAL_PREMIUM_AMOUNT',
    'ADMINISTRATION_CHARGES_AMOUNT',
    'AMOUNT_RECEIVED',
    'AUTO_ADJUSTED_PREMIUM_AMOUNT',
    'AUTO_ADJUSTMENT_DISCOUNT_LIMIT_AMOUNT',
    'AUTO_ADJUSTMENT_LOADING_LIMIT_AMOUNT',
    'BANK_CHARGES_AMOUNT',
    'BASE_PREMIUM',
    'CESS_AMOUNT',
    'CGST_AMOUNT',
    'COMMISSION_AMOUNT',
    'COMMISSION_CHANGE_EFFECTIVE_DATE',
    'COVER_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE',
    'DISCOUNT_AMOUNT',
    'ELAPSED_PERIOD_PREMIUM_AMOUNT',
    'GROSS_PREMIUM',
    'GST_BIFURCATION',
    'GST_TDS_AMOUNT',
    'GST_TYPE',
    'IGST_AMOUNT',
    'LOADING_AMOUNT',
    'MANUAL_REFUND_AMOUNT',
    'NET_PREMIUM',
    'NET_PREMIUM_IN_PREMIUM_CURRENCY',
    'NEW_PREMIUM_INDICATOR',
    'POLICY_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE',
    'POLICY_PREMIUM_IN_BASE_CURRENCY',
    'POLICY_PREMIUM_IN_TRANSACTION_CURRENCY',
    'POLICY_PREMIUM_VALUE',
    'PREMIUM_ADJUSTMENT_AMOUNT',
    'PREMIUM_ADJUSTMENT_TYPE',
    'PREMIUM_AFTER_LOADING_AMOUNT',
    'PREMIUM_AMOUNT_IN_BHD',
    'PREMIUM_BEFORE_LOADING_AMOUNT',
    'PREMIUM_CALCULATOR_URN',
    'PREMIUM_COLLECTED_AMOUNT',
    'PREMIUM_CURRENCY_CODE',
    'PREMIUM_CURRENCY_EXCHANGE_RATE',
    'PREMIUM_FLOAT_ACCOUNT_TYPE',
    'PREMIUM_FREQUENCY',
    'PRIVILEGE_SCHEME_CODE',
    'REFUND_AMOUNT',
    'RETAINED_ADMIN_CHARGES_AMOUNT',
    'RISK_LOADING_TYPE',
    'RISK_PREMIUM_IN_BASE_CURRENCY',
    'RISK_PREMIUM_IN_TRANSACTION_CURRENCY',
    'SERVICE_CHARGE_AMOUNT',
    'SGST_AMOUNT',
    'STAMP_DUTY_RECEIPT_NUMBER',
    'TOTAL_FEES_AMOUNT',
    'TOTAL_PREMIUM_COLLECTED',
    'TOTAL_PREMIUM_DUE',
    'TOTAL_TAX_AMOUNT',
    'TRAVELLING_COMPANION_DISCOUNT_AMOUNT',
    'UNEXPIRED_PERIOD_PREMIUM_AMOUNT',
    'UTGST_AMOUNT',
    'WRITE_OFF_WAIVER_INDICATOR'
] -%}
{%- set sources = [
    {'model': 'sat_quote_rating_maxi_trv', 'system': 'MAXIMUS', 'columns': ['BASE_PREMIUM', 'DISCOUNT_AMOUNT', 'GROSS_PREMIUM', 'LOADING_AMOUNT', 'NET_PREMIUM', 'PREMIUM_FREQUENCY', 'ADDITIONAL_PREMIUM_AMOUNT', 'ADMINISTRATION_CHARGES_AMOUNT', 'AMOUNT_RECEIVED', 'AUTO_ADJUSTED_PREMIUM_AMOUNT', 'AUTO_ADJUSTMENT_DISCOUNT_LIMIT_AMOUNT', 'AUTO_ADJUSTMENT_LOADING_LIMIT_AMOUNT', 'BANK_CHARGES_AMOUNT', 'CESS_AMOUNT', 'CGST_AMOUNT', 'COMMISSION_AMOUNT', 'COMMISSION_CHANGE_EFFECTIVE_DATE', 'COVER_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE', 'ELAPSED_PERIOD_PREMIUM_AMOUNT', 'GST_BIFURCATION', 'GST_TDS_AMOUNT', 'GST_TYPE', 'IGST_AMOUNT', 'MANUAL_REFUND_AMOUNT', 'NET_PREMIUM_IN_PREMIUM_CURRENCY', 'NEW_PREMIUM_INDICATOR', 'POLICY_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE', 'POLICY_PREMIUM_IN_BASE_CURRENCY', 'POLICY_PREMIUM_IN_TRANSACTION_CURRENCY', 'POLICY_PREMIUM_VALUE', 'PREMIUM_ADJUSTMENT_AMOUNT', 'PREMIUM_ADJUSTMENT_TYPE', 'PREMIUM_AFTER_LOADING_AMOUNT', 'PREMIUM_AMOUNT_IN_BHD', 'PREMIUM_BEFORE_LOADING_AMOUNT', 'PREMIUM_CALCULATOR_URN', 'PREMIUM_COLLECTED_AMOUNT', 'PREMIUM_CURRENCY_CODE', 'PREMIUM_CURRENCY_EXCHANGE_RATE', 'PREMIUM_FLOAT_ACCOUNT_TYPE', 'PRIVILEGE_SCHEME_CODE', 'REFUND_AMOUNT', 'RETAINED_ADMIN_CHARGES_AMOUNT', 'RISK_LOADING_TYPE', 'RISK_PREMIUM_IN_BASE_CURRENCY', 'RISK_PREMIUM_IN_TRANSACTION_CURRENCY', 'SERVICE_CHARGE_AMOUNT', 'SGST_AMOUNT', 'STAMP_DUTY_RECEIPT_NUMBER', 'TOTAL_FEES_AMOUNT', 'TOTAL_PREMIUM_COLLECTED', 'TOTAL_PREMIUM_DUE', 'TOTAL_TAX_AMOUNT', 'TRAVELLING_COMPANION_DISCOUNT_AMOUNT', 'UNEXPIRED_PERIOD_PREMIUM_AMOUNT', 'UTGST_AMOUNT', 'WRITE_OFF_WAIVER_INDICATOR']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        QUOTE_HKEY,
        '{{ s.system }}' as SOURCE_SYSTEM,
        {%- for c in payload %}
        {%- if c in s.columns %}
        {{ c }},
        {%- else %}
        cast(null as varchar) as {{ c }},
        {%- endif %}
        {%- endfor %}
        LOAD_DATETIME,
        {{ loop.index }} as SOURCE_RANK
    from {{ ref(s.model) }}
    qualify row_number() over (partition by QUOTE_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
{%- endfor %}
unioned as (
    {%- for s in sources %}
    select * from src_{{ loop.index }}
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
stitched as (
    select
        QUOTE_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by QUOTE_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by QUOTE_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by QUOTE_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['QUOTE_HKEY', 'SOURCE_SYSTEM'], alias='QUOTE_SYSTEM_HKEY') }},
    QUOTE_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
