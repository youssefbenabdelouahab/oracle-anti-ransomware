-- Creation de la table des alertes de securite
-- Executer avec LAB_MONITOR dans FREEPDB1

SET SQLBLANKLINES ON

CREATE TABLE SECURITY_ALERTS (

    -- Identifiant unique de l'alerte
    ALERT_ID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Horodatage de la detection
    DETECTED_AT TIMESTAMP WITH TIME ZONE
        DEFAULT SYSTIMESTAMP NOT NULL,

    -- Debut de la fenetre d'observation
    WINDOW_START TIMESTAMP WITH TIME ZONE NOT NULL,

    -- Identification de la session suspecte
    SESSION_SID NUMBER NOT NULL,
    SESSION_SERIAL NUMBER NOT NULL,
    SESSION_USERNAME VARCHAR2(128) NOT NULL,

    -- Indicateurs ayant declenche l'alerte
    DML_COUNT NUMBER NOT NULL,
    ROWS_AFFECTED NUMBER NOT NULL,

    -- Motif de generation de l'alerte
    REASON VARCHAR2(200) NOT NULL,

    -- Etat de traitement de l'alerte
    STATUS VARCHAR2(15) DEFAULT 'OPEN' NOT NULL,

    -- Verification des valeurs autorisees
    CONSTRAINT CK_ALERT_STATUS
        CHECK (STATUS IN ('OPEN', 'CONTAINED', 'FAILED')),

    CONSTRAINT CK_ALERT_DML_COUNT
        CHECK (DML_COUNT >= 0),

    CONSTRAINT CK_ALERT_ROWS
        CHECK (ROWS_AFFECTED >= 0)
);