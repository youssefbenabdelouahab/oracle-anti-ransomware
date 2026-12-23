-- Procedure de detection des activites suspectes
-- Executer avec LAB_MONITOR dans FREEPDB1

SET SQLBLANKLINES ON

CREATE OR REPLACE PROCEDURE DETECT_SUSPICIOUS_ACTIVITY
AUTHID DEFINER
IS
    -- Seuils de detection du laboratoire
    c_max_operations CONSTANT NUMBER := 10;
    c_max_rows CONSTANT NUMBER := 20;

    -- Fenetre d'observation de 60 secondes
    v_now TIMESTAMP WITH TIME ZONE := SYSTIMESTAMP;
    v_window_start TIMESTAMP WITH TIME ZONE;

    -- Variables de traitement des alertes
    v_exists NUMBER;
    v_reason VARCHAR2(200);

BEGIN
    -- Calculer le debut de la fenetre
    v_window_start := v_now - INTERVAL '60' SECOND;

    -- Parcourir les sessions depassant les seuils
    FOR rec IN (
        SELECT SESSION_SID,
               SESSION_SERIAL,
               SESSION_USERNAME,
               COUNT(*) AS DML_COUNT,
               SUM(ROWS_AFFECTED) AS TOTAL_ROWS,
               MAX(EVENT_TIME) AS LAST_EVENT_TIME
        FROM DML_EVENTS
        WHERE EVENT_TIME >= v_window_start
        AND EVENT_TIME <= v_now
        AND SESSION_USERNAME = 'LAB_TEST'
        GROUP BY SESSION_SID,
                 SESSION_SERIAL,
                 SESSION_USERNAME
        HAVING COUNT(*) >= c_max_operations
        OR SUM(ROWS_AFFECTED) >= c_max_rows
    )
    LOOP
        -- Determiner le motif de l'alerte
        IF rec.DML_COUNT >= c_max_operations
           AND rec.TOTAL_ROWS >= c_max_rows THEN

            v_reason := 'Deux seuils atteints';

        ELSIF rec.DML_COUNT >= c_max_operations THEN

            v_reason := 'Frequence DML excessive';

        ELSE

            v_reason := 'Volume de lignes excessif';

        END IF;

        -- Verifier si une alerte existe deja
        SELECT COUNT(*)
        INTO v_exists
        FROM SECURITY_ALERTS
        WHERE SESSION_SID = rec.SESSION_SID
        AND SESSION_SERIAL = rec.SESSION_SERIAL
        AND SESSION_USERNAME = rec.SESSION_USERNAME
        AND (
            STATUS = 'OPEN'
            OR DETECTED_AT >= rec.LAST_EVENT_TIME
        );

        -- Generer une alerte uniquement si necessaire
        IF v_exists = 0 THEN

            INSERT INTO SECURITY_ALERTS (
                DETECTED_AT,
                WINDOW_START,
                SESSION_SID,
                SESSION_SERIAL,
                SESSION_USERNAME,
                DML_COUNT,
                ROWS_AFFECTED,
                REASON
            )
            VALUES (
                v_now,
                v_window_start,
                rec.SESSION_SID,
                rec.SESSION_SERIAL,
                rec.SESSION_USERNAME,
                rec.DML_COUNT,
                rec.TOTAL_ROWS,
                v_reason
            );

        END IF;

    END LOOP;

    -- Enregistrer les alertes generees
    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;

END;
/

SHOW ERRORS PROCEDURE DETECT_SUSPICIOUS_ACTIVITY