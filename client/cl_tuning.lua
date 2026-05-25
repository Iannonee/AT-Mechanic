local currentVehicle  = nil
local originalData    = nil
local tuningOwner     = nil

-- Raccoglie tutti i dati correnti del veicolo da inviare alla NUI
local function BuildVehicleData(vehicle)
    local data = {}

    data.modelName = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    data.plate     = GetVehicleNumberPlateText(vehicle)

    -- Colori primario/secondario, perlato, cerchi
    local p, s     = GetVehicleColours(vehicle)
    local wp, wc   = GetVehicleExtraColours(vehicle)
    local hasCustP = GetIsVehiclePrimaryColourCustom(vehicle)
    local hasCustS = GetIsVehicleSecondaryColourCustom(vehicle)
    local cr, cg, cb     = 0, 0, 0
    local cr2, cg2, cb2  = 0, 0, 0
    if hasCustP then cr,  cg,  cb  = GetVehicleCustomPrimaryColour(vehicle)   end
    if hasCustS then cr2, cg2, cb2 = GetVehicleCustomSecondaryColour(vehicle) end

    data.colors = {
        primary         = p,
        secondary       = s,
        pearlescent     = wp,
        wheel           = wc,
        customPrimary   = hasCustP and { r = cr,  g = cg,  b = cb  } or nil,
        customSecondary = hasCustS and { r = cr2, g = cg2, b = cb2 } or nil,
    }

    data.windowTint  = GetVehicleWindowTint(vehicle)
    data.plateStyle  = GetVehicleNumberPlateTextIndex(vehicle)

    data.toggles = {
        turbo = IsToggleModOn(vehicle, 18),
        xenon = IsToggleModOn(vehicle, 22),
    }

    -- Colore e stato neon
    local nr, ng, nb = GetVehicleNeonColour(vehicle)
    data.neon = {
        L = GetVehicleNeonEnabled(vehicle, 0),
        R = GetVehicleNeonEnabled(vehicle, 1),
        F = GetVehicleNeonEnabled(vehicle, 2),
        B = GetVehicleNeonEnabled(vehicle, 3),
        r = nr, g = ng, b = nb,
    }

    data.wheels = {
        wheelType = GetVehicleWheelType(vehicle),
        index     = GetVehicleMod(vehicle, 23),
        color     = wc,
    }

    -- Mod disponibili (slot 0-48)
    data.mods = {}
    for slot = 0, 48 do
        local count = GetNumVehicleMods(vehicle, slot)
        if count > 0 then
            local slotName   = GetModSlotName(vehicle, slot)
            local currentMod = GetVehicleMod(vehicle, slot)
            local options    = { { index = -1, label = 'Stock' } }
            for i = 0, count - 1 do
                local label = GetVehicleModName(vehicle, slot, i, false)
                if not label or label == '' then label = 'Mod ' .. (i + 1) end
                options[#options + 1] = { index = i, label = label }
            end
            data.mods[#data.mods + 1] = {
                slot    = slot,
                name    = slotName,
                current = currentMod,
                options = options,
            }
        end
    end

    -- Extra disponibili (id 0-12)
    data.extras = {}
    for i = 0, 12 do
        if DoesExtraExist(vehicle, i) then
            data.extras[#data.extras + 1] = {
                id = i,
                on = IsVehicleExtraTurnedOn(vehicle, i),
            }
        end
    end

    return data
end

-- Ripristina lo snapshot originale sul veicolo (usato da cancel e reset)
local function RestoreOriginalData(vehicle, snap)
    if not vehicle or not snap then return end

    -- Colori
    if snap.colors then
        if snap.colors.customPrimary then
            local c = snap.colors.customPrimary
            SetVehicleCustomPrimaryColour(vehicle, c.r, c.g, c.b)
        else
            local cur_p, cur_s = GetVehicleColours(vehicle)
            SetVehicleColours(vehicle, snap.colors.primary, cur_s)
        end

        if snap.colors.customSecondary then
            local c = snap.colors.customSecondary
            SetVehicleCustomSecondaryColour(vehicle, c.r, c.g, c.b)
        else
            local cur_p, cur_s = GetVehicleColours(vehicle)
            SetVehicleColours(vehicle, cur_p, snap.colors.secondary)
        end

        SetVehicleExtraColours(vehicle, snap.colors.pearlescent, snap.colors.wheel)
    end

    -- Tinta finestrini
    SetVehicleWindowTint(vehicle, snap.windowTint)

    -- Stile targa
    SetVehicleNumberPlateTextIndex(vehicle, snap.plateStyle)
    SetVehicleNumberPlateText(vehicle, snap.plate)

    -- Toggle mod
    if snap.toggles then
        ToggleVehicleMod(vehicle, 18, snap.toggles.turbo)
        ToggleVehicleMod(vehicle, 22, snap.toggles.xenon)
    end

    -- Neon
    if snap.neon then
        SetVehicleNeonEnabled(vehicle, 0, snap.neon.L)
        SetVehicleNeonEnabled(vehicle, 1, snap.neon.R)
        SetVehicleNeonEnabled(vehicle, 2, snap.neon.F)
        SetVehicleNeonEnabled(vehicle, 3, snap.neon.B)
        SetVehicleNeonColour(vehicle, snap.neon.r, snap.neon.g, snap.neon.b)
    end

    -- Cerchi
    if snap.wheels then
        SetVehicleWheelType(vehicle, snap.wheels.wheelType)
        SetVehicleMod(vehicle, 23, snap.wheels.index, false)
        local curP, _ = GetVehicleExtraColours(vehicle)
        SetVehicleExtraColours(vehicle, curP, snap.wheels.color)
    end

    -- Tutte le mod
    if snap.mods then
        for _, modData in ipairs(snap.mods) do
            SetVehicleMod(vehicle, modData.slot, modData.current, false)
        end
    end

    -- Extra
    if snap.extras then
        for _, extra in ipairs(snap.extras) do
            SetVehicleExtra(vehicle, extra.id, not extra.on)
        end
    end
end

-- NUI callback: anteprima mod slot
RegisterNUICallback('previewMod', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        SetVehicleMod(currentVehicle, tonumber(data.slot), tonumber(data.index), false)
    end
    cb('ok')
end)

-- NUI callback: anteprima colore indice GTA
RegisterNUICallback('previewColor', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        local p, s = GetVehicleColours(currentVehicle)
        if data.which == 'primary' then
            SetVehicleColours(currentVehicle, tonumber(data.index), s)
        else
            SetVehicleColours(currentVehicle, p, tonumber(data.index))
        end
    end
    cb('ok')
end)

-- NUI callback: anteprima colore RGB custom
RegisterNUICallback('previewColorRGB', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        local r, g, b = tonumber(data.r), tonumber(data.g), tonumber(data.b)
        if data.which == 'primary' then
            SetVehicleCustomPrimaryColour(currentVehicle, r, g, b)
        else
            SetVehicleCustomSecondaryColour(currentVehicle, r, g, b)
        end
    end
    cb('ok')
end)

-- NUI callback: anteprima cerchi
RegisterNUICallback('previewWheels', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        local wheelType = tonumber(data.wheelType)
        local index     = tonumber(data.index)
        local color     = tonumber(data.color)
        SetVehicleWheelType(currentVehicle, wheelType)
        SetVehicleMod(currentVehicle, 23, index, false)
        local curP, _ = GetVehicleExtraColours(currentVehicle)
        SetVehicleExtraColours(currentVehicle, curP, color)
    end
    cb('ok')
end)

-- NUI callback: anteprima tinta finestrini
RegisterNUICallback('previewTint', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        SetVehicleWindowTint(currentVehicle, tonumber(data.index))
    end
    cb('ok')
end)

-- NUI callback: anteprima neon lato
RegisterNUICallback('previewNeon', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        local sideMap = { L = 0, R = 1, F = 2, B = 3 }
        local sideIdx = sideMap[data.side]
        if sideIdx ~= nil then
            SetVehicleNeonEnabled(currentVehicle, sideIdx, data.enabled)
        end
    end
    cb('ok')
end)

-- NUI callback: anteprima colore neon RGB
RegisterNUICallback('previewNeonColor', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        SetVehicleNeonColour(currentVehicle, tonumber(data.r), tonumber(data.g), tonumber(data.b))
    end
    cb('ok')
end)

-- NUI callback: anteprima toggle (turbo/xenon)
RegisterNUICallback('previewToggle', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        local modMap = { turbo = 18, xenon = 22 }
        local modIdx = modMap[data.mod]
        if modIdx then
            ToggleVehicleMod(currentVehicle, modIdx, data.enabled)
        end
    end
    cb('ok')
end)

-- NUI callback: anteprima extra
RegisterNUICallback('previewExtra', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        SetVehicleExtra(currentVehicle, tonumber(data.id), not data.enabled)
    end
    cb('ok')
end)

-- NUI callback: anteprima stile targa
RegisterNUICallback('previewPlateStyle', function(data, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) then
        SetVehicleNumberPlateTextIndex(currentVehicle, tonumber(data.index))
    end
    cb('ok')
end)

-- NUI callback: conferma modifiche e pagamento
RegisterNUICallback('confirm', function(data, cb)
    local totalCost   = tonumber(data.totalCost) or 0
    local ownerSource = tonumber(data.ownerSource) or tuningOwner
    local plateText   = tostring(data.plateText or '')

    local result = lib.callback.await('at-mechanic:server:payTuning', false, {
        ownerSource = ownerSource,
        totalCost   = totalCost,
    })

    if result and result.ok then
        if currentVehicle and DoesEntityExist(currentVehicle) then
            -- Applica il testo targa se cambiato
            if plateText ~= '' then
                SetVehicleNumberPlateText(currentVehicle, plateText:upper():sub(1, 8))
            end
        end
        Bridge.Notify(Locale.tuning_confirm, 'success')
        SetNuiFocus(false, false)
        currentVehicle = nil
        originalData   = nil
        cb({ ok = true })
    else
        Bridge.Notify(Locale.no_money_client, 'error')
        cb({ ok = false })
    end
end)

-- NUI callback: annulla e ripristina snapshot originale
RegisterNUICallback('cancel', function(_, cb)
    if currentVehicle and DoesEntityExist(currentVehicle) and originalData then
        RestoreOriginalData(currentVehicle, originalData)
    end
    Bridge.Notify(Locale.tuning_cancel, 'info')
    SetNuiFocus(false, false)
    currentVehicle = nil
    originalData   = nil
    cb('ok')
end)

-- Target globale su tutti i veicoli per apertura tuning
exports.ox_target:addGlobalVehicle({
    options = {
        {
            name    = 'at_mech_tuning',
            label   = Locale.open_tuning,
            icon    = 'fa-solid fa-sliders',
            canInteract = function()
                return Bridge.IsMechanic() and IsOnDuty
            end,
            onSelect = function(data)
                -- Recupera il veicolo dall'entità del target
                local vehicle = data.entity
                if not vehicle or not DoesEntityExist(vehicle) then
                    local ped    = PlayerPedId()
                    local coords = GetEntityCoords(ped)
                    vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 5.0, 0, 71)
                end

                if not vehicle or vehicle == 0 then
                    Bridge.Notify(Locale.no_vehicle, 'error')
                    return
                end

                currentVehicle = vehicle
                tuningOwner    = NetworkGetEntityOwner(vehicle)

                -- Costruisce lo snapshot originale per il revert
                originalData = BuildVehicleData(vehicle)

                local sendData       = BuildVehicleData(vehicle)
                sendData.ownerSource = tuningOwner

                SendNUIMessage({ action = 'open', data = sendData, ownerSource = tuningOwner })
                SetNuiFocus(true, true)
            end,
        },
    },
})
