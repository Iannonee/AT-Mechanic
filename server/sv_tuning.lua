-- Callback: gestisce il pagamento del tuning
lib.callback.register('at-mechanic:server:payTuning', function(source, data)
    if not Bridge.IsMechanic(source) then
        return { ok = false, reason = 'not_mechanic' }
    end

    local ownerSource = tonumber(data.ownerSource)
    local totalCost   = tonumber(data.totalCost)

    if not ownerSource or not totalCost then
        return { ok = false, reason = 'invalid_data' }
    end

    -- Costo zero: nessun addebito necessario
    if totalCost <= 0 then
        return { ok = true }
    end

    -- Verifica e rimuove denaro dal proprietario del veicolo
    local removed = Bridge.RemoveMoney(ownerSource, totalCost)
    if not removed then
        return { ok = false, reason = 'no_money_client' }
    end

    -- Accredita il ricavato alla cassa officina
    MySQL.query(
        "UPDATE `mechanic_society` SET `balance` = `balance` + ? WHERE `society_name` = ?",
        { totalCost, Config.SocietyName }
    )

    if Config.Debug then lib.print.debug('at-mechanic: payTuning totalCost=' .. totalCost) end

    return { ok = true }
end)
