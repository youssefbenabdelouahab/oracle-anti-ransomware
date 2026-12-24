-- Procedure de journalisation des operations DML
-- Executer avec le compte LAB_MONITOR

SET SQLBLANKLINES ON

CREATE OR REPLACE PROCEDURE LOG_DML_EVENT (
    p_table_name IN VARCHAR2,
    p_operation IN VARCHAR2,
    p_rows_affected IN NUMBER
)
AUTHID DEFINER
IS
    -- Transaction independante de la transaction applicative
    PRAGMA AUTONOMOUS_TRANSACTION;

    -- Informations de la session surveillee
    v_sid NUMBER;
    v_serial NUMBER;
    v_username VARCHAR2(128);

BEGIN
    -- Identifier l'utilisateur connecte
    v_username := SYS_CONTEXT('USERENV', 'SESSION_USER');

    -- Surveiller uniquement le compte de test
    IF v_username <> 'LAB_TEST' THEN
        RETURN;
    END IF;

    -- Recuperer le SID de la session actuelle
    v_sid := TO_NUMBER(SYS_CONTEXT('USERENV', 'SID'));

    -- Recuperer le numero de serie de la session
    SELECT SERIAL#
    INTO v_serial
    FROM V$SESSION
    WHERE SID = v_sid
    AND USERNAME = v_username;

    -- Enregistrer l'evenement dans le journal de securite
    INSERT INTO DML_EVENTS (
        SESSION_SID,
        SESSION_SERIAL,
        SESSION_USERNAME,
        TABLE_NAME,
        OPERATION,
        ROWS_AFFECTED
    )
    VALUES (
        v_sid,
        v_serial,
        v_username,
        p_table_name,
        p_operation,
        p_rows_affected
    );

    -- Valider uniquement l'evenement de securite
    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        -- Annuler la journalisation en cas d'erreur
        ROLLBACK;

        -- Transmettre l'erreur a l'appelant
        RAISE;
END;
/

SHOW ERRORS PROCEDURE LOG_DML_EVENT