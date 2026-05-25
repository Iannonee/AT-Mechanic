-- Creazione tabelle DB e reset duty all'avvio della risorsa
MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `mechanic_employees` (
            `id`         INT AUTO_INCREMENT PRIMARY KEY,
            `citizen_id` VARCHAR(50)  NOT NULL,
            `name`       VARCHAR(100) NOT NULL,
            `grade`      INT          NOT NULL DEFAULT 0,
            `grade_name` VARCHAR(50)  NOT NULL DEFAULT 'Apprendista',
            `salary`     INT          NOT NULL DEFAULT 150,
            `on_duty`    TINYINT(1)   NOT NULL DEFAULT 0,
            `hired_at`   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
            INDEX `idx_citizen` (`citizen_id`)
        )
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `mechanic_society` (
            `id`           INT AUTO_INCREMENT PRIMARY KEY,
            `society_name` VARCHAR(50) NOT NULL UNIQUE,
            `balance`      BIGINT      NOT NULL DEFAULT 0,
            `last_updated` TIMESTAMP   DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]])

    MySQL.query(
        "INSERT IGNORE INTO `mechanic_society` (`society_name`, `balance`) VALUES (?, 0)",
        { Config.SocietyName }
    )

    -- Resetta il turno di tutti i dipendenti al riavvio
    MySQL.query("UPDATE `mechanic_employees` SET `on_duty` = 0")

    if Config.Debug then lib.print.debug('at-mechanic: DB inizializzato') end
end)
