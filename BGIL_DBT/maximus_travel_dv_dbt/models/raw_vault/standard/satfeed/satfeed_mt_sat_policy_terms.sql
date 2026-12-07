{{ config(materialized='view') }}

-- FEED for SAT_POLICY_TERMS (target track): unions 1 feeder(s) (merged with the former aug feed).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 8 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_POLICY_TERMS to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        POLICY_HKEY as POLICY_HKEY,
        GEOGRAPHICAL_SCOPE as GEOGRAPHICAL_SCOPE,
        CUSTOMISED_PRODUCT_INDICATOR as CUSTOMISED_PRODUCT_INDICATOR,
        EXCLUDED_COUNTRIES_DESCRIPTION as EXCLUDED_COUNTRIES_DESCRIPTION,
        EXCLUDED_COUNTRIES_REMARKS as EXCLUDED_COUNTRIES_REMARKS,
        EXCLUDED_EVENTS_DESCRIPTION as EXCLUDED_EVENTS_DESCRIPTION,
        EXCLUDED_EVENTS_REMARKS as EXCLUDED_EVENTS_REMARKS,
        MANDATORY_QUESTIONNAIRE_INDICATOR as MANDATORY_QUESTIONNAIRE_INDICATOR,
        UNDERWRITING_RULES_BYPASSED_INDICATOR as UNDERWRITING_RULES_BYPASSED_INDICATOR,
        HASHDIFF_POLICY_TERMS as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_polp_sp_pv') }}
    where POLICY_HKEY is not null
