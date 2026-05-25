-- Dizionario animazioni e props per ogni tipo di riparazione
local RepairAnims = {
    full = {
        dict  = 'mini@repair',
        anim  = 'fixing_a_ped',
        prop  = { model = 'prop_tool_wrench', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
    },
    wheel = {
        dict  = 'anim@amb@business@weed@weed_inspecting_lo_med_plnt@',
        anim  = 'weed_crouch_checkingleaves_idle_01_inspector',
        prop  = { model = 'prop_tool_jackstand', bone = 57005, pos = vec3(0.0, 0.0, -0.2), rot = vec3(0.0, 0.0, 0.0) },
    },
    wash = {
        dict  = 'anim@heists@ornate_bank@guards',
        anim  = 'idle',
        prop  = { model = 'prop_sponge_001', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
    },
}

-- Carica un dizionario di animazioni in modo asincrono
local function LoadAnimDict(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        local timeout = 0
        while not HasAnimDictLoaded(dict) and timeout < 100 do
            Wait(50)
            timeout = timeout + 1
        end
    end
end

-- Crea un prop attaccato al ped per l'animazione
local function CreateAnimProp(ped, propData)
    local model = GetHashKey(propData.model)
    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 100 do
        Wait(50)
        timeout = timeout + 1
    end
    local prop = CreateObject(model, 0, 0, 0, true, true, true)
    AttachEntityToEntity(
        prop, ped, GetPedBoneIndex(ped, propData.bone),
        propData.pos.x, propData.pos.y, propData.pos.z,
        propData.rot.x, propData.rot.y, propData.rot.z,
        true, true, false, true, 1, true
    )
    SetModelAsNoLongerNeeded(model)
    return prop
end

-- Applica le native di riparazione in base al tipo
local function ApplyRepair(vehicle, repairType)
    if repairType == 'full' then
        SetVehicleFixed(vehicle)
        SetVehicleDeformationFixed(vehicle)
        SetVehicleEngineHealth(vehicle, 1000.0)
        SetVehicleBodyHealth(vehicle, 1000.0)
    elseif repairType == 'wheel' then
        for i = 0, 5 do
            SetVehicleTyreFixed(vehicle, i)
        end
    elseif repairType == 'wash' then
        WashDecalsFromVehicle(vehicle, 1.0)
        SetVehicleDirtLevel(vehicle, 0.0)
    end
end

-- Messaggio di successo per tipo riparazione
local function GetSuccessMessage(repairType)
    if repairType == 'full'  then return Locale.repair_success end
    if repairType == 'wheel' then return Locale.wheel_success  end
    if repairType == 'wash'  then return Locale.wash_success   end
    return Locale.repair_success
end

-- Logica principale di riparazione: verifica, callback server, animazione, applicazione
local function DoRepair(repairType)
    if not Bridge.IsMechanic() then
        Bridge.Notify(Locale.not_mechanic, 'error')
        return
    end
    if not IsOnDuty then
        Bridge.Notify(Locale.not_on_duty, 'error')
        return
    end

    -- Cerca il veicolo più vicino
    local ped     = PlayerPedId()
    local coords  = GetEntityCoords(ped)
    local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)

    if not vehicle or vehicle == 0 then
        Bridge.Notify(Locale.no_vehicle, 'error')
        return
    end

    -- Richiesta al server: verifica item/fondi e transazione
    local result = lib.callback.await('at-mechanic:server:doRepair', false, {
        repairType  = repairType,
        ownerSource = NetworkGetEntityOwner(vehicle),
    })

    if not result or not result.ok then
        local reason = result and result.reason or 'error'
        if reason == 'no_items' then
            Bridge.Notify(Locale.no_items, 'error')
        elseif reason == 'no_money_client' then
            Bridge.Notify(Locale.no_money_client, 'error')
        else
            Bridge.Notify(Locale.not_mechanic, 'error')
        end
        return
    end

    -- Avvia progress bar con animazione
    local animData = RepairAnims[repairType]
    local duration = Config.RepairDuration[repairType] or 5000

    LoadAnimDict(animData.dict)

    local prop = CreateAnimProp(ped, animData.prop)
    TaskPlayAnim(ped, animData.dict, animData.anim, 8.0, -8.0, -1, 49, 0, false, false, false)

    local completed = lib.progressBar({
        duration = duration,
        label    = Locale.repair_in_progress,
        useWhileDead   = false,
        canCancel      = false,
        disable        = { car = true, move = true, combat = true },
        anim           = { dict = animData.dict, clip = animData.anim },
    })

    -- Rimuove prop e stop animazione
    ClearPedTasks(ped)
    if DoesEntityExist(prop) then
        DetachEntity(prop, true, true)
        DeleteObject(prop)
    end

    if completed then
        ApplyRepair(vehicle, repairType)
        Bridge.Notify(GetSuccessMessage(repairType), 'success')
    end
end

-- Target globale su tutti i veicoli per le tre opzioni di riparazione
exports.ox_target:addGlobalVehicle({
    options = {
        {
            name    = 'at_mech_repair_full',
            label   = Locale.repair_vehicle,
            icon    = 'fa-solid fa-wrench',
            canInteract = function()
                return Bridge.IsMechanic() and IsOnDuty
            end,
            onSelect = function()
                DoRepair('full')
            end,
        },
        {
            name    = 'at_mech_repair_wheel',
            label   = Locale.repair_wheels,
            icon    = 'fa-solid fa-circle',
            canInteract = function()
                return Bridge.IsMechanic() and IsOnDuty
            end,
            onSelect = function()
                DoRepair('wheel')
            end,
        },
        {
            name    = 'at_mech_wash_vehicle',
            label   = Locale.wash_vehicle,
            icon    = 'fa-solid fa-droplet',
            canInteract = function()
                return Bridge.IsMechanic() and IsOnDuty
            end,
            onSelect = function()
                DoRepair('wash')
            end,
        },
    },
})
