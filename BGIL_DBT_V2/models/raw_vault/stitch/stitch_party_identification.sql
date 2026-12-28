{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_PARTY_IDENTIFICATION, PARTY grain, one row per PARTY_HKEY PER SYSTEM, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_party_identification_opus_prtnr, sat_party_identification_opus_trv
--       MAXIMUS = sat_party_identification_maxi_prtnr, sat_party_identification_maxi_trv
--     plain columns: first non-null in src_n order (= old union order); Opus and Maximus values are NEVER mixed.
--     variant columns (AADHAAR_NUMBER, CKYCNUMBER, GSTIN, PAN_NUMBER, PASSPORT_NUMBER, VOTER_ID_NUMBER): the per-source objects of the LOB sats of the same system are MERGED
--     (flatten + object_agg); a source with no values is left out.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key; PARTY_HKEY is kept for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of that system, never current_timestamp.
--   * The variant columns are part of the HASHDIFF.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = ['AADHAAR_NUMBER', 'AADHAAR_VERIFICATION_STATUS', 'ADDRESSPROOFTYPE', 'AGE_PROOF_TYPE', 'CIN_NUMBER', 'CKYCNUMBER', 'DRIVING_LICENCE_EXPIRY_DATE', 'DRIVING_LICENCE_NUMBER', 'EIAACCOUNTDETAILS', 'EIA_AVAILABLE_INDICATOR', 'EIA_CREDIT_REQUIRED_INDICATOR', 'EIA_LINKED_DATE', 'EIA_NUMBER', 'EIA_REQUIRED_INDICATOR', 'FORM60INDICATOR', 'GSTIN', 'GST_REGISTRATION_STATUS', 'GST_TAXPAYER_TYPE', 'IDENTIFICATION_EXPIRY_DATE', 'IDENTIFICATION_ISSUE_DATE', 'IDENTIFICATION_ISSUING_AUTHORITY', 'IDENTIFICATION_NUMBER', 'IDENTIFICATION_TYPE_CODE', 'IDENTIFICATION_VERIFIED_INDICATOR', 'INSURANCEREPOSITORYNAME', 'NAMEASPERIDENTIFICATION', 'NREGA_CARD_NUMBER', 'OVDCATEGORYOTHERDETAIL', 'OVD_CATEGORY', 'PAN_NUMBER', 'PAN_VERIFICATION_STATUS', 'PASSPORTEXPIRYDATE', 'PASSPORT_FILE_NUMBER', 'PASSPORT_ISSUING_COUNTRY', 'PASSPORT_NUMBER', 'TAN_NUMBER', 'VATREGISTRATIONNUMBER', 'VOTER_ID_NUMBER'] %}
{%- set ts_columns = ['DRIVING_LICENCE_EXPIRY_DATE', 'EIA_LINKED_DATE', 'IDENTIFICATION_EXPIRY_DATE', 'IDENTIFICATION_ISSUE_DATE'] -%}
{%- set date_columns = [] -%}
with
src_1 as (
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        AADHAAR_NUMBER,
        cast(null as varchar) as AADHAAR_VERIFICATION_STATUS,
        cast(null as varchar) as ADDRESSPROOFTYPE,
        AGE_PROOF_TYPE,
        cast(null as varchar) as CIN_NUMBER,
        CKYCNUMBER,
        cast(null as varchar) as DRIVING_LICENCE_EXPIRY_DATE,
        cast(null as varchar) as DRIVING_LICENCE_NUMBER,
        cast(null as varchar) as EIAACCOUNTDETAILS,
        cast(null as varchar) as EIA_AVAILABLE_INDICATOR,
        cast(null as varchar) as EIA_CREDIT_REQUIRED_INDICATOR,
        cast(null as varchar) as EIA_LINKED_DATE,
        EIA_NUMBER,
        cast(null as varchar) as EIA_REQUIRED_INDICATOR,
        cast(null as varchar) as FORM60INDICATOR,
        GSTIN,
        GST_REGISTRATION_STATUS,
        GST_TAXPAYER_TYPE,
        cast(null as varchar) as IDENTIFICATION_EXPIRY_DATE,
        cast(null as varchar) as IDENTIFICATION_ISSUE_DATE,
        cast(null as varchar) as IDENTIFICATION_ISSUING_AUTHORITY,
        IDENTIFICATION_NUMBER,
        cast(null as varchar) as IDENTIFICATION_TYPE_CODE,
        cast(null as varchar) as IDENTIFICATION_VERIFIED_INDICATOR,
        cast(null as varchar) as INSURANCEREPOSITORYNAME,
        cast(null as varchar) as NAMEASPERIDENTIFICATION,
        cast(null as varchar) as NREGA_CARD_NUMBER,
        cast(null as varchar) as OVDCATEGORYOTHERDETAIL,
        cast(null as varchar) as OVD_CATEGORY,
        PAN_NUMBER,
        cast(null as varchar) as PAN_VERIFICATION_STATUS,
        cast(null as varchar) as PASSPORTEXPIRYDATE,
        cast(null as varchar) as PASSPORT_FILE_NUMBER,
        cast(null as varchar) as PASSPORT_ISSUING_COUNTRY,
        PASSPORT_NUMBER,
        TAN_NUMBER,
        VATREGISTRATIONNUMBER,
        VOTER_ID_NUMBER,
        LOAD_DATETIME,
        1 as SOURCE_RANK
    from {{ ref('sat_party_identification_opus_prtnr') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
),
src_2 as (
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        AADHAAR_NUMBER,
        cast(null as varchar) as AADHAAR_VERIFICATION_STATUS,
        cast(null as varchar) as ADDRESSPROOFTYPE,
        cast(null as varchar) as AGE_PROOF_TYPE,
        cast(null as varchar) as CIN_NUMBER,
        cast(null as variant) as CKYCNUMBER,
        cast(null as varchar) as DRIVING_LICENCE_EXPIRY_DATE,
        cast(null as varchar) as DRIVING_LICENCE_NUMBER,
        cast(null as varchar) as EIAACCOUNTDETAILS,
        cast(null as varchar) as EIA_AVAILABLE_INDICATOR,
        cast(null as varchar) as EIA_CREDIT_REQUIRED_INDICATOR,
        cast(null as varchar) as EIA_LINKED_DATE,
        EIA_NUMBER,
        cast(null as varchar) as EIA_REQUIRED_INDICATOR,
        cast(null as varchar) as FORM60INDICATOR,
        GSTIN,
        cast(null as varchar) as GST_REGISTRATION_STATUS,
        cast(null as varchar) as GST_TAXPAYER_TYPE,
        cast(null as varchar) as IDENTIFICATION_EXPIRY_DATE,
        cast(null as varchar) as IDENTIFICATION_ISSUE_DATE,
        cast(null as varchar) as IDENTIFICATION_ISSUING_AUTHORITY,
        cast(null as varchar) as IDENTIFICATION_NUMBER,
        cast(null as varchar) as IDENTIFICATION_TYPE_CODE,
        cast(null as varchar) as IDENTIFICATION_VERIFIED_INDICATOR,
        cast(null as varchar) as INSURANCEREPOSITORYNAME,
        cast(null as varchar) as NAMEASPERIDENTIFICATION,
        cast(null as varchar) as NREGA_CARD_NUMBER,
        cast(null as varchar) as OVDCATEGORYOTHERDETAIL,
        cast(null as varchar) as OVD_CATEGORY,
        cast(null as variant) as PAN_NUMBER,
        cast(null as varchar) as PAN_VERIFICATION_STATUS,
        cast(null as varchar) as PASSPORTEXPIRYDATE,
        cast(null as varchar) as PASSPORT_FILE_NUMBER,
        cast(null as varchar) as PASSPORT_ISSUING_COUNTRY,
        PASSPORT_NUMBER,
        cast(null as varchar) as TAN_NUMBER,
        cast(null as varchar) as VATREGISTRATIONNUMBER,
        cast(null as variant) as VOTER_ID_NUMBER,
        LOAD_DATETIME,
        2 as SOURCE_RANK
    from {{ ref('sat_party_identification_opus_trv') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
),
src_3 as (
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        AADHAAR_NUMBER,
        AADHAAR_VERIFICATION_STATUS,
        ADDRESSPROOFTYPE,
        AGE_PROOF_TYPE,
        CIN_NUMBER,
        CKYCNUMBER,
        DRIVING_LICENCE_EXPIRY_DATE,
        DRIVING_LICENCE_NUMBER,
        EIAACCOUNTDETAILS,
        EIA_AVAILABLE_INDICATOR,
        EIA_CREDIT_REQUIRED_INDICATOR,
        EIA_LINKED_DATE,
        EIA_NUMBER,
        EIA_REQUIRED_INDICATOR,
        FORM60INDICATOR,
        GSTIN,
        GST_REGISTRATION_STATUS,
        GST_TAXPAYER_TYPE,
        IDENTIFICATION_EXPIRY_DATE,
        IDENTIFICATION_ISSUE_DATE,
        IDENTIFICATION_ISSUING_AUTHORITY,
        IDENTIFICATION_NUMBER,
        IDENTIFICATION_TYPE_CODE,
        IDENTIFICATION_VERIFIED_INDICATOR,
        INSURANCEREPOSITORYNAME,
        NAMEASPERIDENTIFICATION,
        NREGA_CARD_NUMBER,
        OVDCATEGORYOTHERDETAIL,
        OVD_CATEGORY,
        PAN_NUMBER,
        PAN_VERIFICATION_STATUS,
        PASSPORTEXPIRYDATE,
        PASSPORT_FILE_NUMBER,
        PASSPORT_ISSUING_COUNTRY,
        PASSPORT_NUMBER,
        TAN_NUMBER,
        cast(null as varchar) as VATREGISTRATIONNUMBER,
        VOTER_ID_NUMBER,
        LOAD_DATETIME,
        3 as SOURCE_RANK
    from {{ ref('sat_party_identification_maxi_prtnr') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
),
src_4 as (
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        AADHAAR_NUMBER,
        AADHAAR_VERIFICATION_STATUS,
        cast(null as varchar) as ADDRESSPROOFTYPE,
        AGE_PROOF_TYPE,
        CIN_NUMBER,
        CKYCNUMBER,
        DRIVING_LICENCE_EXPIRY_DATE,
        DRIVING_LICENCE_NUMBER,
        cast(null as varchar) as EIAACCOUNTDETAILS,
        cast(null as varchar) as EIA_AVAILABLE_INDICATOR,
        cast(null as varchar) as EIA_CREDIT_REQUIRED_INDICATOR,
        cast(null as varchar) as EIA_LINKED_DATE,
        EIA_NUMBER,
        cast(null as varchar) as EIA_REQUIRED_INDICATOR,
        cast(null as varchar) as FORM60INDICATOR,
        GSTIN,
        GST_REGISTRATION_STATUS,
        GST_TAXPAYER_TYPE,
        IDENTIFICATION_EXPIRY_DATE,
        IDENTIFICATION_ISSUE_DATE,
        IDENTIFICATION_ISSUING_AUTHORITY,
        IDENTIFICATION_NUMBER,
        cast(null as varchar) as IDENTIFICATION_TYPE_CODE,
        IDENTIFICATION_VERIFIED_INDICATOR,
        INSURANCEREPOSITORYNAME,
        cast(null as varchar) as NAMEASPERIDENTIFICATION,
        NREGA_CARD_NUMBER,
        cast(null as varchar) as OVDCATEGORYOTHERDETAIL,
        OVD_CATEGORY,
        PAN_NUMBER,
        PAN_VERIFICATION_STATUS,
        PASSPORTEXPIRYDATE,
        cast(null as varchar) as PASSPORT_FILE_NUMBER,
        cast(null as varchar) as PASSPORT_ISSUING_COUNTRY,
        PASSPORT_NUMBER,
        TAN_NUMBER,
        cast(null as varchar) as VATREGISTRATIONNUMBER,
        VOTER_ID_NUMBER,
        LOAD_DATETIME,
        4 as SOURCE_RANK
    from {{ ref('sat_party_identification_maxi_trv') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
),
unioned as (
    select * from src_1
    union all
    select * from src_2
    union all
    select * from src_3
    union all
    select * from src_4
),
stitched as (
    select
        PARTY_HKEY,
        SOURCE_SYSTEM,
        first_value(AADHAAR_VERIFICATION_STATUS) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as AADHAAR_VERIFICATION_STATUS,
        first_value(ADDRESSPROOFTYPE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as ADDRESSPROOFTYPE,
        first_value(AGE_PROOF_TYPE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as AGE_PROOF_TYPE,
        first_value(CIN_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as CIN_NUMBER,
        first_value(DRIVING_LICENCE_EXPIRY_DATE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as DRIVING_LICENCE_EXPIRY_DATE,
        first_value(DRIVING_LICENCE_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as DRIVING_LICENCE_NUMBER,
        first_value(EIAACCOUNTDETAILS) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as EIAACCOUNTDETAILS,
        first_value(EIA_AVAILABLE_INDICATOR) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as EIA_AVAILABLE_INDICATOR,
        first_value(EIA_CREDIT_REQUIRED_INDICATOR) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as EIA_CREDIT_REQUIRED_INDICATOR,
        first_value(EIA_LINKED_DATE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as EIA_LINKED_DATE,
        first_value(EIA_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as EIA_NUMBER,
        first_value(EIA_REQUIRED_INDICATOR) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as EIA_REQUIRED_INDICATOR,
        first_value(FORM60INDICATOR) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as FORM60INDICATOR,
        first_value(GST_REGISTRATION_STATUS) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as GST_REGISTRATION_STATUS,
        first_value(GST_TAXPAYER_TYPE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as GST_TAXPAYER_TYPE,
        first_value(IDENTIFICATION_EXPIRY_DATE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as IDENTIFICATION_EXPIRY_DATE,
        first_value(IDENTIFICATION_ISSUE_DATE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as IDENTIFICATION_ISSUE_DATE,
        first_value(IDENTIFICATION_ISSUING_AUTHORITY) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as IDENTIFICATION_ISSUING_AUTHORITY,
        first_value(IDENTIFICATION_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as IDENTIFICATION_NUMBER,
        first_value(IDENTIFICATION_TYPE_CODE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as IDENTIFICATION_TYPE_CODE,
        first_value(IDENTIFICATION_VERIFIED_INDICATOR) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as IDENTIFICATION_VERIFIED_INDICATOR,
        first_value(INSURANCEREPOSITORYNAME) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as INSURANCEREPOSITORYNAME,
        first_value(NAMEASPERIDENTIFICATION) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as NAMEASPERIDENTIFICATION,
        first_value(NREGA_CARD_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as NREGA_CARD_NUMBER,
        first_value(OVDCATEGORYOTHERDETAIL) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as OVDCATEGORYOTHERDETAIL,
        first_value(OVD_CATEGORY) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as OVD_CATEGORY,
        first_value(PAN_VERIFICATION_STATUS) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as PAN_VERIFICATION_STATUS,
        first_value(PASSPORTEXPIRYDATE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as PASSPORTEXPIRYDATE,
        first_value(PASSPORT_FILE_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as PASSPORT_FILE_NUMBER,
        first_value(PASSPORT_ISSUING_COUNTRY) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as PASSPORT_ISSUING_COUNTRY,
        first_value(TAN_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as TAN_NUMBER,
        first_value(VATREGISTRATIONNUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as VATREGISTRATIONNUMBER,
        max(LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
),
v_AADHAAR_NUMBER as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as AADHAAR_NUMBER
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.AADHAAR_NUMBER) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_CKYCNUMBER as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as CKYCNUMBER
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.CKYCNUMBER) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_GSTIN as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as GSTIN
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.GSTIN) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_PAN_NUMBER as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as PAN_NUMBER
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.PAN_NUMBER) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_PASSPORT_NUMBER as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as PASSPORT_NUMBER
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.PASSPORT_NUMBER) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_VOTER_ID_NUMBER as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as VOTER_ID_NUMBER
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.VOTER_ID_NUMBER) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
joined as (
    select
        o.PARTY_HKEY,
        o.SOURCE_SYSTEM,
        o.AADHAAR_VERIFICATION_STATUS,
        o.ADDRESSPROOFTYPE,
        o.AGE_PROOF_TYPE,
        o.CIN_NUMBER,
        o.DRIVING_LICENCE_EXPIRY_DATE,
        o.DRIVING_LICENCE_NUMBER,
        o.EIAACCOUNTDETAILS,
        o.EIA_AVAILABLE_INDICATOR,
        o.EIA_CREDIT_REQUIRED_INDICATOR,
        o.EIA_LINKED_DATE,
        o.EIA_NUMBER,
        o.EIA_REQUIRED_INDICATOR,
        o.FORM60INDICATOR,
        o.GST_REGISTRATION_STATUS,
        o.GST_TAXPAYER_TYPE,
        o.IDENTIFICATION_EXPIRY_DATE,
        o.IDENTIFICATION_ISSUE_DATE,
        o.IDENTIFICATION_ISSUING_AUTHORITY,
        o.IDENTIFICATION_NUMBER,
        o.IDENTIFICATION_TYPE_CODE,
        o.IDENTIFICATION_VERIFIED_INDICATOR,
        o.INSURANCEREPOSITORYNAME,
        o.NAMEASPERIDENTIFICATION,
        o.NREGA_CARD_NUMBER,
        o.OVDCATEGORYOTHERDETAIL,
        o.OVD_CATEGORY,
        o.PAN_VERIFICATION_STATUS,
        o.PASSPORTEXPIRYDATE,
        o.PASSPORT_FILE_NUMBER,
        o.PASSPORT_ISSUING_COUNTRY,
        o.TAN_NUMBER,
        o.VATREGISTRATIONNUMBER,
        v_AADHAAR_NUMBER.AADHAAR_NUMBER::variant as AADHAAR_NUMBER,
        v_CKYCNUMBER.CKYCNUMBER::variant as CKYCNUMBER,
        v_GSTIN.GSTIN::variant as GSTIN,
        v_PAN_NUMBER.PAN_NUMBER::variant as PAN_NUMBER,
        v_PASSPORT_NUMBER.PASSPORT_NUMBER::variant as PASSPORT_NUMBER,
        v_VOTER_ID_NUMBER.VOTER_ID_NUMBER::variant as VOTER_ID_NUMBER,
        o.LOAD_DATETIME
    from one_row_per_system o
    left join v_AADHAAR_NUMBER on v_AADHAAR_NUMBER.PARTY_HKEY = o.PARTY_HKEY and v_AADHAAR_NUMBER.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_CKYCNUMBER on v_CKYCNUMBER.PARTY_HKEY = o.PARTY_HKEY and v_CKYCNUMBER.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_GSTIN on v_GSTIN.PARTY_HKEY = o.PARTY_HKEY and v_GSTIN.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_PAN_NUMBER on v_PAN_NUMBER.PARTY_HKEY = o.PARTY_HKEY and v_PAN_NUMBER.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_PASSPORT_NUMBER on v_PASSPORT_NUMBER.PARTY_HKEY = o.PARTY_HKEY and v_PASSPORT_NUMBER.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_VOTER_ID_NUMBER on v_VOTER_ID_NUMBER.PARTY_HKEY = o.PARTY_HKEY and v_VOTER_ID_NUMBER.SOURCE_SYSTEM = o.SOURCE_SYSTEM
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {%- if c in date_columns %}
    ({{ parse_ts(c) }})::date as {{ c }},
    {%- elif c in ts_columns %}
    {{ parse_ts(c) }} as {{ c }},
    {%- else %}
    {{ c }},
    {%- endif %}
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from joined
