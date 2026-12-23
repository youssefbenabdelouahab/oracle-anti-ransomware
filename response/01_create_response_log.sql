SET SQLBLANKLINES ON

-- Creation du journal des actions de reponse
CREATE TABLE LAB_RESPONSE.RESPONSE_LOG (

    -- Identifiant unique de l'action
    RESPONSE_ID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Identifiant de l'alerte associee
    ALERT_ID NUMBER NOT NULL,

    -- Date et heure d'enregistrement de l'action
    ACTION_TIME TIMESTAMP WITH TIME ZONE
        DEFAULT SYSTIMESTAMP NOT NULL,

    -- Identification de la session cible
    SESSION_SID NUMBER NOT NULL,
    SESSION_SERIAL NUMBER NOT NULL,
    SESSION_USERNAME VARCHAR2(128) NOT NULL,

    -- Nature de l'action de reponse
    ACTION_NAME VARCHAR2(30) NOT NULL,

    -- Resultat de l'action
    RESULT VARCHAR2(10) NOT NULL,

    -- Informations complementaires
    DETAILS VARCHAR2(1000),

    -- Controle des actions autorisees dans le journal
    CONSTRAINT CK_RESPONSE_ACTION CHECK (
        ACTION_NAME IN (
            'LOCK_ACCOUNT',
            'KILL_SESSION',
            'VERIFY_CONTAINMENT',
            'SKIP_ALERT',
            'RESPONSE_ERROR'
        )
    ),

    -- Controle des resultats possibles
    CONSTRAINT CK_RESPONSE_RESULT CHECK (
        RESULT IN (
            'SUCCESS',
            'FAILED',
            'SKIPPED',
            'PENDING'
        )
    )
);