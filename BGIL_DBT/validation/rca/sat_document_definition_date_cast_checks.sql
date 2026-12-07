-- RCA: sat_document_definition date columns (EXPIRY_DATE, ISSUE_DATE, RECEIVED_DATE).
-- Stage 1 now casts these with try_to_timestamp_ntz(...)::date (Snowflake AUTO format).
-- A value in a format AUTO cannot read (e.g. DD/MM/YYYY) silently becomes NULL.
-- Each query counts raw values that are non-empty but fail the cast, and shows a few samples.
-- Replace the <..._DB>.<..._SCHEMA> placeholders with each project's raw database/schema
-- (opus_partner: partner_test_raw vars; maximus_partner: maximus_partner_raw_*; maximus_travel: mt_raw_*).
-- Expected result: FAILED = 0 in every row. If not, tell the builder the sample format so the cast gets an explicit format.

-- OPUS PARTNER: EXPIRY_DATE
select 'OPUS_PARTNER' lob, 'BJAZ_T_KYC_POA_DOCUMENT' tbl, 'EXPIRY_DATE' col,
       count_if(nullif(trim("EXPIRY_DATE"::varchar), '') is not null) non_empty,
       count_if(nullif(trim("EXPIRY_DATE"::varchar), '') is not null and try_to_timestamp_ntz(nullif(trim("EXPIRY_DATE"::varchar), '')) is null) failed,
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim("EXPIRY_DATE"::varchar), '')) is null, nullif(trim("EXPIRY_DATE"::varchar), ''), null)), 0, 5) failed_samples
from <PARTNER_TEST_RAW_DB>.<PARTNER_TEST_RAW_SCHEMA>.BJAZ_T_KYC_POA_DOCUMENT
union all
select 'OPUS_PARTNER', 'BJAZ_T_KYC_POI_DOCUMENT', 'EXPIRY_DATE',
       count_if(nullif(trim("EXPIRY_DATE"::varchar), '') is not null),
       count_if(nullif(trim("EXPIRY_DATE"::varchar), '') is not null and try_to_timestamp_ntz(nullif(trim("EXPIRY_DATE"::varchar), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim("EXPIRY_DATE"::varchar), '')) is null, nullif(trim("EXPIRY_DATE"::varchar), ''), null)), 0, 5)
from <PARTNER_TEST_RAW_DB>.<PARTNER_TEST_RAW_SCHEMA>.BJAZ_T_KYC_POI_DOCUMENT
union all
-- MAXIMUS PARTNER: ISSUE_DATE <- DOCUMENT_GENERATION_DATE
select 'MAXIMUS_PARTNER', 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_DOCUMENT_DETAIL', 'DOCUMENT_GENERATION_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), ''), null)), 0, 5)
from <MAXIMUS_PARTNER_RAW_DB>.<MAXIMUS_PARTNER_RAW_SCHEMA>.BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_DOCUMENT_DETAIL
union all
-- MAXIMUS TRAVEL: RECEIVED_DATE <- DOCUMENT_RECEIVED_DATE / INWARD_DATE
select 'MAXIMUS_TRAVEL', 'CLAIM_ATTRIBUTE_MULTI_SET_..._PIVOT_VW', 'DOCUMENT_RECEIVED_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW
union all
select 'MAXIMUS_TRAVEL', 'CLAIM_ATTRIBUTE_MULTI_SET_..._PIVOT_VW', 'INWARD_DATE',
       count_if(nullif(trim(to_varchar("INWARD_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("INWARD_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("INWARD_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("INWARD_DATE")), '')) is null, nullif(trim(to_varchar("INWARD_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW
union all
select 'MAXIMUS_TRAVEL', 'CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW', 'DOCUMENT_RECEIVED_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW
union all
select 'MAXIMUS_TRAVEL', 'CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW', 'INWARD_DATE',
       count_if(nullif(trim(to_varchar("INWARD_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("INWARD_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("INWARD_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("INWARD_DATE")), '')) is null, nullif(trim(to_varchar("INWARD_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW
union all
select 'MAXIMUS_TRAVEL', 'CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW', 'DOCUMENT_RECEIVED_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW
union all
-- MAXIMUS TRAVEL: ISSUE_DATE <- DOCUMENT_GENERATION_DATE (5 document tables)
select 'MAXIMUS_TRAVEL', 'CLAIM_DETAILS_DOCUMENT_DETAILS', 'DOCUMENT_GENERATION_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_DOCUMENT_DETAILS
union all
select 'MAXIMUS_TRAVEL', 'POLICY_DETAILS_DOCUMENT_DETAILS', 'DOCUMENT_GENERATION_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DOCUMENT_DETAILS
union all
select 'MAXIMUS_TRAVEL', 'INSURED_DETAILS_DOCUMENT_DETAILS', 'DOCUMENT_GENERATION_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_DOCUMENT_DETAILS
union all
select 'MAXIMUS_TRAVEL', 'MEMBER_DETAILS_DOCUMENT_DETAIL', 'DOCUMENT_GENERATION_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_DOCUMENT_DETAIL
union all
select 'MAXIMUS_TRAVEL', 'PROPOSER_DETAILS_DOCUMENT_DETAIL', 'DOCUMENT_GENERATION_DATE',
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null),
       count_if(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '') is not null and try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null),
       array_slice(array_unique_agg(iff(try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), '')) is null, nullif(trim(to_varchar("DOCUMENT_GENERATION_DATE")), ''), null)), 0, 5)
from <MT_RAW_DB>.<MT_RAW_SCHEMA>.NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_DOCUMENT_DETAIL;
