
SET SQLBLANKLINES ON

-- Procedure de confinement d'une session suspecte
CREATE OR REPLACE PROCEDURE LAB_RESPONSE.CONTAIN_SUSPICIOUS_SESSION (
    p_alert_id IN NUMBER
)
AUTHID DEFINER
IS
    PRAGMA AUTONOMOUS_TRANSACTION;

    -- Informations relatives a l'alerte
    v_sid NUMBER;
    v_serial NUMBER;
    v_username VARCHAR2(128);
    v_status VARCHAR2(15);
    v_detected_at TIMESTAMP WITH TIME ZONE;

    -- Variables de verification
    v_count NUMBER;
    v_account_status VARCHAR2(32);
    v_error VARCHAR2(1000);

    -- Procedure interne de journalisation
    PROCEDURE write_log (
        p_action IN VARCHAR2,
        p_result IN VARCHAR2,
        p_details IN VARCHAR2
    )
    IS
    BEGIN
        INSERT INTO LAB_RESPONSE.RESPONSE_LOG (
            ALERT_ID,
            SESSION_SID,
            SESSION_SERIAL,
            SESSION_USERNAME,
            ACTION_NAME,
            RESULT,
            DETAILS
        )
        VALUES (
            p_alert_id,
            v_sid,
            v_serial,
            v_username,
            p_action,
            p_result,
            p_details
        );

        COMMIT;
    END write_log;

BEGIN
    -- 1. Verification du conteneur
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'FREEPDB1' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Conteneur non autorise');
    END IF;

    -- 2. Recuperation des informations de l'alerte
    SELECT SESSION_SID,
           SESSION_SERIAL,
           SESSION_USERNAME,
           STATUS,
           DETECTED_AT
    INTO v_sid,
         v_serial,
         v_username,
         v_status,
         v_detected_at
    FROM LAB_MONITOR.SECURITY_ALERTS
    WHERE ALERT_ID = p_alert_id;

    -- 3. Verification du compte autorise
    IF v_username <> 'LAB_TEST' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Compte non autorise');
    END IF;

    -- 4. Verification du statut de l'alerte
    IF v_status <> 'OPEN' THEN
        RAISE_APPLICATION_ERROR(-20003, 'Alerte deja traitee');
    END IF;

    -- 5. Protection contre les anciennes alertes
    IF v_detected_at < SYSTIMESTAMP - INTERVAL '120' SECOND
       OR v_detected_at > SYSTIMESTAMP THEN
        RAISE_APPLICATION_ERROR(-20004, 'Alerte hors delai');
    END IF;

    -- 6. Verification de l'identite de la session
    SELECT COUNT(*)
    INTO v_count
    FROM SYS.V_$SESSION
    WHERE SID = v_sid
    AND SERIAL# = v_serial
    AND USERNAME = 'LAB_TEST'
    AND TYPE = 'USER'
    AND STATUS <> 'KILLED'
    AND CON_ID = TO_NUMBER(SYS_CONTEXT('USERENV', 'CON_ID'));

    IF v_count <> 1 THEN
        write_log(
            'SKIP_ALERT',
            'SKIPPED',
            'Session cible introuvable ou deja terminee'
        );

        RETURN;
    END IF;

    BEGIN
        -- 7. Verrouillage du compte de test
        EXECUTE IMMEDIATE
            'ALTER USER LAB_TEST ACCOUNT LOCK';

        write_log(
            'LOCK_ACCOUNT',
            'SUCCESS',
            'Commande de verrouillage executee'
        );

        -- 8. Terminaison de la session suspecte
        EXECUTE IMMEDIATE
            'ALTER SYSTEM KILL SESSION '''
            || TO_CHAR(v_sid, 'FM9999999990')
            || ','
            || TO_CHAR(v_serial, 'FM9999999990')
            || ''' IMMEDIATE';

        write_log(
            'KILL_SESSION',
            'SUCCESS',
            'Commande de terminaison executee'
        );

        -- 9. Verification de l'etat du compte
        SELECT ACCOUNT_STATUS
        INTO v_account_status
        FROM SYS.DBA_USERS
        WHERE USERNAME = 'LAB_TEST';

        -- 10. Verification des sessions restantes
        SELECT COUNT(*)
        INTO v_count
        FROM SYS.V_$SESSION
        WHERE USERNAME = 'LAB_TEST'
        AND TYPE = 'USER'
        AND STATUS <> 'KILLED'
        AND CON_ID = TO_NUMBER(SYS_CONTEXT('USERENV', 'CON_ID'));

        -- 11. Evaluation du resultat du confinement
        IF v_account_status LIKE '%LOCKED%'
           AND v_account_status NOT LIKE '%TIMED%'
           AND v_count = 0 THEN

            UPDATE LAB_MONITOR.SECURITY_ALERTS
            SET STATUS = 'CONTAINED'
            WHERE ALERT_ID = p_alert_id;

            write_log(
                'VERIFY_CONTAINMENT',
                'SUCCESS',
                'Compte verrouille et aucune session non KILLED'
            );

        ELSE
            UPDATE LAB_MONITOR.SECURITY_ALERTS
            SET STATUS = 'FAILED'
            WHERE ALERT_ID = p_alert_id;

            write_log(
                'VERIFY_CONTAINMENT',
                'FAILED',
                'Confinement incomplet. Sessions restantes : '
                || v_count
            );
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            -- 12. Enregistrement des erreurs de reponse
            v_error := SUBSTR(SQLERRM, 1, 1000);

            IF SQLCODE = -31 THEN
                write_log(
                    'KILL_SESSION',
                    'PENDING',
                    v_error
                );
            END IF;

            UPDATE LAB_MONITOR.SECURITY_ALERTS
            SET STATUS = 'FAILED'
            WHERE ALERT_ID = p_alert_id;

            write_log(
                'RESPONSE_ERROR',
                'FAILED',
                v_error
            );
    END;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20005, 'Alerte introuvable');

    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SHOW ERRORS PROCEDURE LAB_RESPONSE.CONTAIN_SUSPICIOUS_SESSION
