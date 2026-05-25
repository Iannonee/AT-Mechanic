-- Toggle servizio: invia lo stato al server e notifica il giocatore
RegisterNetEvent('at-mechanic:client:toggleDuty', function()
    if not Bridge.IsMechanic() then
        Bridge.Notify(Locale.not_mechanic, 'error')
        return
    end

    local newDuty = not IsOnDuty
    TriggerServerEvent('at-mechanic:server:setDuty', newDuty)
    Bridge.Notify(newDuty and Locale.duty_on or Locale.duty_off, newDuty and 'success' or 'info')
end)

-- Apre il pannello del dipendente con opzioni promuovi/retrocedi/licenzia
local function OpenEmployeeMenu(emp)
    local gradeMax = Config.BossGrade
    local gradeMin = 0

    lib.registerContext({
        id    = 'at_mech_employee_' .. emp.citizen_id,
        title = emp.name .. ' — ' .. emp.grade_name,
        menu  = 'at_mech_boss_employees',
        options = {
            {
                title    = Locale.promote,
                icon     = 'fa-solid fa-arrow-up',
                disabled = emp.grade >= gradeMax,
                onSelect = function()
                    TriggerServerEvent('at-mechanic:server:setGrade', {
                        citizenId = emp.citizen_id,
                        grade     = emp.grade + 1,
                    })
                end,
            },
            {
                title    = Locale.demote,
                icon     = 'fa-solid fa-arrow-down',
                disabled = emp.grade <= gradeMin,
                onSelect = function()
                    TriggerServerEvent('at-mechanic:server:setGrade', {
                        citizenId = emp.citizen_id,
                        grade     = emp.grade - 1,
                    })
                end,
            },
            {
                title    = Locale.fire,
                icon     = 'fa-solid fa-user-minus',
                onSelect = function()
                    TriggerServerEvent('at-mechanic:server:firePlayer', {
                        citizenId = emp.citizen_id,
                    })
                end,
            },
        },
    })
    lib.showContext('at_mech_employee_' .. emp.citizen_id)
end

-- Mostra la lista dei dipendenti con la loro situazione
local function OpenEmployeesList()
    local employees = lib.callback.await('at-mechanic:server:getEmployees', false)
    if not employees or #employees == 0 then
        Bridge.Notify('Nessun dipendente trovato.', 'info')
        return
    end

    local options = {}
    for _, emp in ipairs(employees) do
        local dutyLabel = emp.on_duty == 1 and '🟢 In servizio' or '🔴 Fuori servizio'
        options[#options + 1] = {
            title    = emp.name,
            description = emp.grade_name .. ' — ' .. dutyLabel,
            icon     = 'fa-solid fa-user',
            onSelect = function()
                OpenEmployeeMenu(emp)
            end,
        }
    end

    lib.registerContext({
        id      = 'at_mech_boss_employees',
        title   = Locale.employee_list,
        menu    = 'at_mech_boss_main',
        options = options,
    })
    lib.showContext('at_mech_boss_employees')
end

-- Gestisce la cassa officina: mostra saldo e permette il prelievo
local function OpenSocietyFunds()
    local balance = lib.callback.await('at-mechanic:server:getSocietyBalance', false)
    if balance == nil then
        Bridge.Notify(Locale.boss_only, 'error')
        return
    end

    lib.registerContext({
        id    = 'at_mech_society_funds',
        title = Locale.society_funds,
        menu  = 'at_mech_boss_main',
        options = {
            {
                title       = Locale.balance,
                description = '€ ' .. tostring(balance),
                icon        = 'fa-solid fa-coins',
                disabled    = true,
            },
            {
                title    = Locale.withdraw,
                icon     = 'fa-solid fa-hand-holding-dollar',
                onSelect = function()
                    local input = lib.inputDialog(Locale.withdraw, {
                        { type = 'number', label = Locale.amount_label, required = true, min = 1 },
                    })
                    if not input or not input[1] then return end
                    local amount = tonumber(input[1])
                    if not amount or amount <= 0 then
                        Bridge.Notify(Locale.invalid_amount, 'error')
                        return
                    end
                    TriggerServerEvent('at-mechanic:server:withdrawSociety', { amount = amount })
                end,
            },
        },
    })
    lib.showContext('at_mech_society_funds')
end

-- Apre il menu principale del boss
RegisterNetEvent('at-mechanic:client:openBossMenu', function()
    if not Bridge.IsBoss() then
        Bridge.Notify(Locale.boss_only, 'error')
        return
    end

    lib.registerContext({
        id    = 'at_mech_boss_main',
        title = Locale.open_boss,
        options = {
            {
                title    = Locale.employee_list,
                icon     = 'fa-solid fa-users',
                onSelect = OpenEmployeesList,
            },
            {
                title    = Locale.hire_player,
                icon     = 'fa-solid fa-user-plus',
                onSelect = function()
                    local input = lib.inputDialog(Locale.hire_player, {
                        { type = 'number', label = Locale.player_id_label, required = true, min = 1 },
                    })
                    if not input or not input[1] then return end
                    local targetSource = tonumber(input[1])
                    if not targetSource then
                        Bridge.Notify(Locale.player_not_found, 'error')
                        return
                    end
                    TriggerServerEvent('at-mechanic:server:hirePlayer', { targetSource = targetSource })
                end,
            },
            {
                title    = Locale.society_funds,
                icon     = 'fa-solid fa-building-columns',
                onSelect = OpenSocietyFunds,
            },
        },
    })
    lib.showContext('at_mech_boss_main')
end)
