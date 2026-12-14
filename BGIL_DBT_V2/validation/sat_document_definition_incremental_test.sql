-- sat_document_definition: incremental UPDATE test (Opus)
-- Key under test : PROPOSAL_NUMBER:ABJL-BAG-802150#SINGLE   (already in the sat)
-- Source table   : BAGIC_PREPROD_CURATED_DB.UTILS.BJAZ_T_KYC_OCR  (partner_test_raw)
-- Key expr       : upper(trim(field_type)) || ':' || trim(field_value) || '#' || upper(trim(image_type))
-- Why this works : stitch_document_definition_op keeps the LATEST row per key by inc_job_updated_at, so a new
--                  copy with a newer timestamp and a changed OCR_STATUS (-> verificationstatus, in the hashdiff)
--                  must add exactly ONE new sat version for this key, and nothing else.

-- 0. BEFORE: existing source rows and sat history for the key
select ocr_id, field_type, field_value, image_type, category, file_number, ocr_status, inc_job_updated_at
from BAGIC_PREPROD_CURATED_DB.UTILS.BJAZ_T_KYC_OCR
where upper(trim(field_type)) = 'PROPOSAL_NUMBER' and trim(field_value) = 'ABJL-BAG-802150' and upper(trim(image_type)) = 'SINGLE'
order by inc_job_updated_at desc;

-- sat totals before the change
select count(*) as rows_before, max(load_datetime) as last_ldts, max(dbt_run_ts) as last_run
from BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_document_definition;

-- 1. INSERT one changed copy of the latest existing row (newer timestamp, new OCR_STATUS, new OCR_ID)
insert into BAGIC_PREPROD_CURATED_DB.UTILS.BJAZ_T_KYC_OCR
select * replace (
    (select max(ocr_id) + 1 from BAGIC_PREPROD_CURATED_DB.UTILS.BJAZ_T_KYC_OCR) as ocr_id,
    'INCR_TEST_UPDATED'                                                        as ocr_status,
    current_timestamp()::timestamp_ntz                                         as inc_job_updated_at
)
from BAGIC_PREPROD_CURATED_DB.UTILS.BJAZ_T_KYC_OCR
where upper(trim(field_type)) = 'PROPOSAL_NUMBER' and trim(field_value) = 'ABJL-BAG-802150' and upper(trim(image_type)) = 'SINGLE'
qualify row_number() over (order by inc_job_updated_at desc) = 1;

-- >>> now run:  dbt run --select stitch_document_definition_op+ sat_document_definition   (or your usual sat build)

-- 2. AFTER: only this key should have a new version
select count(*) as new_rows from BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_document_definition
where dbt_run_ts = (select max(dbt_run_ts) from BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_document_definition);   -- expect 1

select * from BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_document_definition
where verificationstatus = 'INCR_TEST_UPDATED';   -- expect 1 row, previous row for the same key still present

-- 3. duplicates after the rerun: 0 rows expected
select document_system_hkey, load_datetime, count(*) from BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_document_definition
group by 1, 2 having count(*) > 1;

-- 4. CLEAN UP when finished (removes the test row; the sat keeps the extra version unless you also delete it)
-- delete from BAGIC_PREPROD_CURATED_DB.UTILS.BJAZ_T_KYC_OCR where ocr_status = 'INCR_TEST_UPDATED';
