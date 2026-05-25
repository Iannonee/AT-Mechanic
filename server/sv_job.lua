-- Aggiorna lo stato di servizio del meccanico nel DB e notifica tutti i client
RegisterNetEvent('at-mechanic:server:setDuty', function(onDuty)
    local source = source
    if not Bridge.IsMechanic(source) then return end

    local citizenId = Bridge.GetIdentifier(source)
    if not citizenId then return end

    MySQL.query(
        "UPDATE `mechanic_employees` SET `on_duty` = ? WHERE `citizen_id` = ?",
        { onDuty and 1 or 0, citizenId }
    )

    -- Recupera la lista aggiornata dei dipendenti in turno
    local onDutyList = MySQL.query.await(
        "SELECT `citizen_id`, `name`, `grade` FROM `mechanic_employees` WHERE `on_duty` = 1"
    )

    TriggerClientEvent('at-mechanic:client:dutyUpdate', -1, onDutyList)

    if Config.Debug then
        lib.print.debug('at-mechanic: setDuty source=' .. source .. ' onDuty=' .. tostring(onDuty))
    end
end)

-- Callback: restituisce la lista completa dei dipendenti
lib.callback.register('at-mechanic:server:getEmployees', function(source)
    if not Bridge.IsMechanic(source) then return {} end

    local employees = MySQL.query.await(
        "SELECT `citizen_id`, `name`, `grade`, `grade_name`, `salary`, `on_duty` FROM `mechanic_employees` ORDER BY `grade` DESC, `name` ASC"
    )
    return employees or {}
end)

-- Assume un nuovo dipendente (solo boss)
RegisterNetEvent('at-mechanic:server:hirePlayer', function(data)
    local source = source
    if not Bridge.IsBoss(source) then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.boss_only, type = 'error' })
        return
    end

    local targetSource = tonumber(data.targetSource)
    if not targetSource or not GetPlayerName(targetSource) then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.player_not_found, type = 'error' })
        return
    end

    local citizenId = Bridge.GetIdentifier(targetSource)
    local name      = Bridge.GetPlayerName(targetSource)

    if not citizenId then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.player_not_found, type = 'error' })
        return
    end

    -- Controlla se è già assunto
    local existing = MySQL.scalar.await(
        "SELECT COUNT(*) FROM `mechanic_employees` WHERE `citizen_id` = ?",
        { citizenId }
    )
    if existing and existing > 0 then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.already_mechanic, type = 'error' })
        return
    end

    local gradeData = Config.Grades[0]
    MySQL.query(
        "INSERT INTO `mechanic_employees` (`citizen_id`, `name`, `grade`, `grade_name`, `salary`) VALUES (?, ?, 0, ?, ?)",
        { citizenId, name, gradeData.label, gradeData.salary }
    )

    TriggerClientEvent('ox_lib:notify', source,       { title = 'Officina', description = Locale.hired,       type = 'success' })
    TriggerClientEvent('ox_lib:notify', targetSource, { title = 'Officina', description = Locale.hired,       type = 'success' })

    if Config.Debug then lib.print.debug('at-mechanic: hirePlayer citizenId=' .. citizenId) end
end)

-- Licenzia un dipendente (solo boss)
RegisterNetEvent('at-mechanic:server:firePlayer', function(data)
    local source = source
    if not Bridge.IsBoss(source) then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.boss_only, type = 'error' })
        return
    end

    local citizenId = data.citizenId
    if not citizenId then return end

    MySQL.query("DELETE FROM `mechanic_employees` WHERE `citizen_id` = ?", { citizenId })

    TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.fired, type = 'success' })

    if Config.Debug then lib.print.debug('at-mechanic: firePlayer citizenId=' .. citizenId) end
end)

-- Aggiorna il grado di un dipendente (solo boss)
RegisterNetEvent('at-mechanic:server:setGrade', function(data)
    local source = source
    if not Bridge.IsBoss(source) then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.boss_only, type = 'error' })
        return
    end

    local citizenId = data.citizenId
    local grade     = tonumber(data.grade)
    if not citizenId or not grade then return end

    local gradeData = Config.Grades[grade]
    if not gradeData then return end

    MySQL.query(
        "UPDATE `mechanic_employees` SET `grade` = ?, `grade_name` = ?, `salary` = ? WHERE `citizen_id` = ?",
        { grade, gradeData.label, gradeData.salary, citizenId }
    )

    TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.grade_updated, type = 'success' })

    if Config.Debug then lib.print.debug('at-mechanic: setGrade citizenId=' .. citizenId .. ' grade=' .. grade) end
end)

-- Callback: restituisce il saldo della cassa (solo boss)
lib.callback.register('at-mechanic:server:getSocietyBalance', function(source)
    if not Bridge.IsBoss(source) then return nil end

    local balance = MySQL.scalar.await(
        "SELECT `balance` FROM `mechanic_society` WHERE `society_name` = ?",
        { Config.SocietyName }
    )
    return balance or 0
end)

-- Preleva denaro dalla cassa (solo boss)
RegisterNetEvent('at-mechanic:server:withdrawSociety', function(data)
    local source = source
    if not Bridge.IsBoss(source) then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.boss_only, type = 'error' })
        return
    end

    local amount = tonumber(data.amount)
    if not amount or amount <= 0 then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.invalid_amount, type = 'error' })
        return
    end

    local balance = MySQL.scalar.await(
        "SELECT `balance` FROM `mechanic_society` WHERE `society_name` = ?",
        { Config.SocietyName }
    )

    if not balance or balance < amount then
        TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.insufficient_funds, type = 'error' })
        return
    end

    MySQL.query(
        "UPDATE `mechanic_society` SET `balance` = `balance` - ? WHERE `society_name` = ?",
        { amount, Config.SocietyName }
    )

    Bridge.AddMoney(source, amount)

    TriggerClientEvent('ox_lib:notify', source, { title = 'Officina', description = Locale.society_withdraw, type = 'success' })

    if Config.Debug then lib.print.debug('at-mechanic: withdrawSociety amount=' .. amount) end
end)

-- Callback: esegue la riparazione verificando item e fondi
lib.callback.register('at-mechanic:server:doRepair', function(source, data)
    if not Bridge.IsMechanic(source) then
        return { ok = false, reason = 'not_mechanic' }
    end

    local repairType  = data.repairType
    local ownerSource = tonumber(data.ownerSource)

    if not repairType or not ownerSource then
        return { ok = false, reason = 'invalid_data' }
    end

    local price    = Config.RepairPrices[repairType]
    local itemData = Config.RepairItems[repairType]

    -- Verifica presenza item nello stash se richiesto
    if itemData and itemData.item then
        local stashItem = exports.ox_inventory:GetItem(Config.StashName, itemData.item, nil, false)
        if not stashItem or stashItem.count < itemData.count then
            return { ok = false, reason = 'no_items' }
        end
    end

    -- Verifica e rimuove denaro dal proprietario del veicolo
    if price and price > 0 then
        local removed = Bridge.RemoveMoney(ownerSource, price)
        if not removed then
            return { ok = false, reason = 'no_money_client' }
        end
    end

    -- Rimuove item dallo stash
    if itemData and itemData.item then
        exports.ox_inventory:RemoveItem(Config.StashName, itemData.item, itemData.count)
    end

    -- Aggiunge il ricavato alla cassa officina
    if price and price > 0 then
        MySQL.query(
            "UPDATE `mechanic_society` SET `balance` = `balance` + ? WHERE `society_name` = ?",
            { price, Config.SocietyName }
        )
    end

    if Config.Debug then lib.print.debug('at-mechanic: doRepair type=' .. repairType) end

    return { ok = true }
end)
