Bridge = {}
local framework = nil

-- Inizializzazione del framework lato server
CreateThread(function()
    if Config.Framework == 'esx' then
        TriggerEvent('esx:getSharedObject', function(obj) framework = obj end)
    elseif Config.Framework == 'qb' then
        framework = exports['qb-core']:GetCoreObject()
    end
end)

-- Restituisce l'oggetto giocatore dal source
function Bridge.GetPlayer(source)
    if Config.Framework == 'esx' then
        return framework.GetPlayerFromId(source)
    else
        return framework.Functions.GetPlayer(source)
    end
end

-- Restituisce il nome del job del giocatore
function Bridge.GetPlayerJob(source)
    local p = Bridge.GetPlayer(source)
    if not p then return nil end
    if Config.Framework == 'esx' then
        return p.getJob().name
    else
        return p.PlayerData.job.name
    end
end

-- Restituisce il grado del job del giocatore
function Bridge.GetPlayerGrade(source)
    local p = Bridge.GetPlayer(source)
    if not p then return 0 end
    if Config.Framework == 'esx' then
        return p.getJob().grade
    else
        return p.PlayerData.job.grade.level
    end
end

-- Restituisce il nome del giocatore
function Bridge.GetPlayerName(source)
    local p = Bridge.GetPlayer(source)
    if not p then return 'Unknown' end
    if Config.Framework == 'esx' then
        return p.getName()
    else
        return p.PlayerData.charinfo.firstname .. ' ' .. p.PlayerData.charinfo.lastname
    end
end

-- Restituisce l'identificatore univoco del giocatore
function Bridge.GetIdentifier(source)
    local p = Bridge.GetPlayer(source)
    if not p then return nil end
    if Config.Framework == 'esx' then
        return p.identifier
    else
        return p.PlayerData.citizenid
    end
end

-- Rimuove denaro dal giocatore, restituisce false se insufficiente
function Bridge.RemoveMoney(source, amount)
    local p = Bridge.GetPlayer(source)
    if not p then return false end
    if Config.Framework == 'esx' then
        if p.getMoney() < amount then return false end
        p.removeMoney(amount)
        return true
    else
        if p.PlayerData.money['cash'] < amount then return false end
        p.Functions.RemoveMoney('cash', amount)
        return true
    end
end

-- Aggiunge denaro al giocatore
function Bridge.AddMoney(source, amount)
    local p = Bridge.GetPlayer(source)
    if not p then return end
    if Config.Framework == 'esx' then
        p.addMoney(amount)
    else
        p.Functions.AddMoney('cash', amount)
    end
end

-- Controlla se il giocatore è un meccanico
function Bridge.IsMechanic(source)
    return Bridge.GetPlayerJob(source) == Config.JobName
end

-- Controlla se il giocatore è il capo officina
function Bridge.IsBoss(source)
    return Bridge.IsMechanic(source) and Bridge.GetPlayerGrade(source) >= Config.BossGrade
end
