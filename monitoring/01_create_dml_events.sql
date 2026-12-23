-- Création de la table de journalisation des opérations DML
-- Exécuter avec le compte LAB_MONITOR dans FREEPDB1

CREATE TABLE DML_EVENTS (

    -- Identifiant unique généré automatiquement
    EVENT_ID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Date et heure de l'opération
    EVENT_TIME TIMESTAMP WITH TIME ZONE
        DEFAULT SYSTIMESTAMP NOT NULL,

    -- Identification de la session Oracle
    SESSION_SID NUMBER NOT NULL,
    SESSION_SERIAL NUMBER NOT NULL,

    -- Identification de l'utilisateur
    SESSION_USERNAME VARCHAR2(128) NOT NULL,

    -- Table concernée par l'opération
    TABLE_NAME VARCHAR2(128) NOT NULL,

    -- Type d'opération DML
    OPERATION VARCHAR2(6) NOT NULL,

    -- Nombre de lignes affectées
    ROWS_AFFECTED NUMBER NOT NULL,

    -- Vérification du type d'opération
    CONSTRAINT CK_DML_OPERATION
        CHECK (OPERATION IN ('INSERT', 'UPDATE', 'DELETE')),

    -- Interdiction des compteurs négatifs
    CONSTRAINT CK_DML_ROWS
        CHECK (ROWS_AFFECTED >= 0)
);