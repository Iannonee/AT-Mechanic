IsOnDuty = false

-- Aggiunge il blip della officina sulla mappa
local function CreateBlip()
    local blip = AddBlipForCoord(Config.Blip.coords.x, Config.Blip.coords.y, Config.Blip.coords.z)
    SetBlipSprite(blip, Config.Blip.sprite)
    SetBlipColour(blip, Config.Blip.color)
    SetBlipScale(blip, Config.Blip.scale)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(Config.Blip.label)
    EndTextCommandSetBlipName(blip)
end

-- Configura le zone ox_target per duty, boss e stash
local function SetupTargetZones()
    local dutyCoords = Config.Markers.duty.coords
    local bossCoords  = Config.Markers.boss.coords
    local stashCoords = Config.Markers.stash.coords

    -- Zona timbra entrata/uscita
    exports.ox_target:addBoxZone({
        coords   = dutyCoords,
        size     = vec3(Config.Markers.duty.size.x, Config.Markers.duty.size.y, Config.Markers.duty.size.z),
        rotation = 0,
        debug    = Config.Debug,
        options  = {
            {
                name    = 'at_mechanic_duty',
                label   = Locale.toggle_duty,
                icon    = 'fa-solid fa-clock',
                canInteract = function()
                    return Bridge.IsMechanic()
                end,
                onSelect = function()
                    TriggerEvent('at-mechanic:client:toggleDuty')
                end,
            },
        },
    })

    -- Zona menu gestione (solo boss)
    exports.ox_target:addBoxZone({
        coords   = bossCoords,
        size     = vec3(Config.Markers.boss.size.x, Config.Markers.boss.size.y, Config.Markers.boss.size.z),
        rotation = 0,
        debug    = Config.Debug,
        options  = {
            {
                name    = 'at_mechanic_boss',
                label   = Locale.open_boss,
                icon    = 'fa-solid fa-briefcase',
                canInteract = function()
                    return Bridge.IsBoss()
                end,
                onSelect = function()
                    TriggerEvent('at-mechanic:client:openBossMenu')
                end,
            },
        },
    })

    -- Zona magazzino ricambi
    exports.ox_target:addBoxZone({
        coords   = stashCoords,
        size     = vec3(Config.Markers.stash.size.x, Config.Markers.stash.size.y, Config.Markers.stash.size.z),
        rotation = 0,
        debug    = Config.Debug,
        options  = {
            {
                name    = 'at_mechanic_stash',
                label   = Locale.open_stash,
                icon    = 'fa-solid fa-box-open',
                canInteract = function()
                    return IsOnDuty
                end,
                onSelect = function()
                    exports.ox_inventory:openInventory('stash', {
                        id     = Config.StashName,
                        slots  = Config.StashSlots,
                        weight = Config.StashWeight,
                    })
                end,
            },
        },
    })
end

-- Comando rapido per timbrare entrata/uscita
RegisterCommand(Config.DutyCommand, function()
    if not Bridge.IsMechanic() then
        Bridge.Notify(Locale.not_mechanic, 'error')
        return
    end
    TriggerEvent('at-mechanic:client:toggleDuty')
end, false)

-- Aggiorna IsOnDuty in base alla lista dei dipendenti in turno ricevuta dal server
RegisterNetEvent('at-mechanic:client:dutyUpdate', function(onDutyList)
    local playerData = Bridge.GetPlayerData()
    local myId

    if Config.Framework == 'esx' then
        myId = playerData.identifier
    else
        myId = playerData.citizenid
    end

    IsOnDuty = false
    if onDutyList then
        for _, emp in ipairs(onDutyList) do
            if emp.citizen_id == myId then
                IsOnDuty = true
                break
            end
        end
    end

    if Config.Debug then lib.print.debug('at-mechanic: dutyUpdate IsOnDuty=' .. tostring(IsOnDuty)) end
end)

-- Avvio: blip e zone target
CreateThread(function()
    -- Attende che il framework sia pronto
    Wait(1000)
    CreateBlip()
    SetupTargetZones()
end)
