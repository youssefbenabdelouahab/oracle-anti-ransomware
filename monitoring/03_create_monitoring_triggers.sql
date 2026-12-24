-- Creation des triggers de surveillance
-- Executer avec SYSDBA dans FREEPDB1

SET SQLBLANKLINES ON

-- Trigger de surveillance de la table DOCUMENTS
CREATE OR REPLACE TRIGGER LAB_APP.TRG_MONITOR_DOCUMENTS
FOR INSERT OR UPDATE OR DELETE ON LAB_APP.DOCUMENTS
COMPOUND TRIGGER

    -- Variables partagees entre les sections
    v_rows NUMBER := 0;
    v_operation VARCHAR2(6);

    BEFORE STATEMENT IS
    BEGIN
        -- Identifier le type d'operation DML
        IF INSERTING THEN
            v_operation := 'INSERT';
        ELSIF UPDATING THEN
            v_operation := 'UPDATE';
        ELSIF DELETING THEN
            v_operation := 'DELETE';
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        -- Incrementer le compteur pour chaque ligne
        v_rows := v_rows + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        -- Enregistrer une seule fois le resultat
        LAB_MONITOR.LOG_DML_EVENT(
            'DOCUMENTS',
            v_operation,
            v_rows
        );
    END AFTER STATEMENT;

END TRG_MONITOR_DOCUMENTS;
/

SHOW ERRORS TRIGGER LAB_APP.TRG_MONITOR_DOCUMENTS

-- Trigger de surveillance de la table FACTURES
CREATE OR REPLACE TRIGGER LAB_APP.TRG_MONITOR_FACTURES
FOR INSERT OR UPDATE OR DELETE ON LAB_APP.FACTURES
COMPOUND TRIGGER

    v_rows NUMBER := 0;
    v_operation VARCHAR2(6);

    BEFORE STATEMENT IS
    BEGIN
        -- Identifier le type d'operation DML
        IF INSERTING THEN
            v_operation := 'INSERT';
        ELSIF UPDATING THEN
            v_operation := 'UPDATE';
        ELSIF DELETING THEN
            v_operation := 'DELETE';
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        -- Compter les lignes affectees
        v_rows := v_rows + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        -- Transmettre les informations au journal
        LAB_MONITOR.LOG_DML_EVENT(
            'FACTURES',
            v_operation,
            v_rows
        );
    END AFTER STATEMENT;

END TRG_MONITOR_FACTURES;
/

SHOW ERRORS TRIGGER LAB_APP.TRG_MONITOR_FACTURES