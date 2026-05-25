Bridge = {}
local framework = nil

-- Inizializzazione del framework condiviso
CreateThread(function()
    if Config.Framework == 'esx' then
        while ESX == nil do
            TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
            Wait(100)
        end
        framework = ESX
    elseif Config.Framework == 'qb' then
        framework = exports['qb-core']:GetCoreObject()
    end
end)

-- Restituisce il nome del job del giocatore
function Bridge.GetPlayerJob()
    if Config.Framework == 'esx' then
        return framework.GetPlayerData().job.name
    else
        return framework.Functions.GetPlayerData().job.name
    end
end

-- Restituisce il grado del job del giocatore
function Bridge.GetPlayerGrade()
    if Config.Framework == 'esx' then
        return framework.GetPlayerData().job.grade
    else
        return framework.Functions.GetPlayerData().job.grade.level
    end
end

-- Restituisce tutti i dati del giocatore
function Bridge.GetPlayerData()
    if Config.Framework == 'esx' then
        return framework.GetPlayerData()
    else
        return framework.Functions.GetPlayerData()
    end
end

-- Mostra una notifica usando ox_lib
function Bridge.Notify(msg, ntype)
    lib.notify({ title = 'Officina', description = msg, type = ntype or 'info' })
end

-- Controlla se il giocatore è un meccanico
function Bridge.IsMechanic()
    return Bridge.GetPlayerJob() == Config.JobName
end

-- Controlla se il giocatore è il capo officina
function Bridge.IsBoss()
    return Bridge.IsMechanic() and Bridge.GetPlayerGrade() >= Config.BossGrade
end
