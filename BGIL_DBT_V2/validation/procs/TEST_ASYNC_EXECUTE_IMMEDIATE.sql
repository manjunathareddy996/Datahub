-- Test: do dynamic-SQL child jobs run in parallel (ASYNC (EXECUTE IMMEDIATE ...) + AWAIT ALL)?
-- One block, nothing permanent: results go to a TEMPORARY table that disappears with the session.
-- 4 jobs each wait 5 s. Result (one row per job):
--     TOTAL_SECONDS ~5   and STARTED_AT within ~1 s of each other  -> parallel
--     TOTAL_SECONDS ~20  and STARTED_AT ~5 s apart                 -> sequential
--     error                                                       -> ASYNC on EXECUTE IMMEDIATE not supported
EXECUTE IMMEDIATE $$
DECLARE
    t0   TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP();
    secs NUMBER(10,3);
    q    VARCHAR;
    res  RESULTSET;
BEGIN
    CREATE OR REPLACE TEMPORARY TABLE ASYNC_TEST_LOG (JOB_NO NUMBER, STARTED_AT TIMESTAMP_LTZ, DETAIL VARCHAR);

    FOR i IN 1 TO 4 DO
        q := 'INSERT INTO ASYNC_TEST_LOG SELECT ' || i || ', CURRENT_TIMESTAMP(), SYSTEM$WAIT(5)';
        ASYNC (EXECUTE IMMEDIATE :q);
    END FOR;
    AWAIT ALL;

    secs := DATEDIFF('millisecond', t0, CURRENT_TIMESTAMP()) / 1000;
    res := (SELECT JOB_NO, STARTED_AT, DETAIL, :secs AS TOTAL_SECONDS,
                   IFF(:secs < 10, 'PARALLEL', 'SEQUENTIAL') AS VERDICT
              FROM ASYNC_TEST_LOG ORDER BY JOB_NO);
    RETURN TABLE(res);
END;
$$;
