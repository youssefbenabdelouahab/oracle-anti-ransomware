-- Planification automatique de la detection
-- Executer avec LAB_MONITOR dans FREEPDB1

SET SQLBLANKLINES ON

BEGIN
    -- Creer une tache planifiee
    DBMS_SCHEDULER.CREATE_JOB (
        job_name        => 'JOB_DETECT_SUSPICIOUS',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'LAB_MONITOR.DETECT_SUSPICIOUS_ACTIVITY',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=SECONDLY;INTERVAL=10',
        enabled         => FALSE,
        auto_drop       => FALSE,
        comments        => 'Detection automatique des activites suspectes'
    );

    -- Journaliser les executions du job
    DBMS_SCHEDULER.SET_ATTRIBUTE (
        name      => 'JOB_DETECT_SUSPICIOUS',
        attribute => 'logging_level',
        value     => DBMS_SCHEDULER.LOGGING_RUNS
    );

    -- Activer la tache planifiee
    DBMS_SCHEDULER.ENABLE (
        'JOB_DETECT_SUSPICIOUS'
    );
END;
/