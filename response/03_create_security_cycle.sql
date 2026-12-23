SET SQLBLANKLINES ON

-- Cycle automatique de detection et de confinement
CREATE OR REPLACE PROCEDURE RUN_SECURITY_CYCLE
AUTHID DEFINER
IS
BEGIN
    -- Detection des activites suspectes
    DETECT_SUSPICIOUS_ACTIVITY;

    -- Selection des alertes recentes et des sessions valides
    FOR rec IN (
        SELECT a.ALERT_ID
        FROM SECURITY_ALERTS a
        WHERE a.STATUS = 'OPEN'
        AND a.SESSION_USERNAME = 'LAB_TEST'
        AND a.DETECTED_AT >= SYSTIMESTAMP - INTERVAL '120' SECOND
        AND a.DETECTED_AT <= SYSTIMESTAMP
        AND EXISTS (
            SELECT 1
            FROM V$SESSION s
            WHERE s.SID = a.SESSION_SID
            AND s.SERIAL# = a.SESSION_SERIAL
            AND s.USERNAME = 'LAB_TEST'
            AND s.TYPE = 'USER'
            AND s.STATUS <> 'KILLED'
        )
        ORDER BY a.DETECTED_AT
    )
    LOOP
        -- Execution automatique du confinement
        LAB_RESPONSE.CONTAIN_SUSPICIOUS_SESSION(
            rec.ALERT_ID
        );
    END LOOP;
END;
/

SHOW ERRORS PROCEDURE RUN_SECURITY_CYCLE