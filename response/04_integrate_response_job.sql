SET SQLBLANKLINES ON

BEGIN
    -- Desactivation temporaire du job
    DBMS_SCHEDULER.DISABLE(
        name => 'JOB_DETECT_SUSPICIOUS',
        force => FALSE
    );

    -- Remplacement de l'action du job
    DBMS_SCHEDULER.SET_ATTRIBUTE(
        name => 'JOB_DETECT_SUSPICIOUS',
        attribute => 'job_action',
        value => 'LAB_MONITOR.RUN_SECURITY_CYCLE'
    );

    -- Reactivation du job
    DBMS_SCHEDULER.ENABLE(
        'JOB_DETECT_SUSPICIOUS'
    );
END;
/