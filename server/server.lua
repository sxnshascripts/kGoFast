ESX = exports["es_extended"]:getSharedObject()

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
        return
    end

    print("^2[INFO]^5 Addon ^0'^3Gofast^0' ^2loaded.")
end)

local GoFastEnCours = false
local DernierGoFast = 0

-- Nombre de policiers minimum requis (modifiable dans gofast.lua si besoin)
local function GetPoliceCount()
    local xPlayers = ESX.GetExtendedPlayers('job', 'police')
    local count = 0
    for i=1, #xPlayers, 1 do
        local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
        -- if xPlayer.job and xPlayer.job.name == 'police' then
            count = count + 1
        -- end
    end
    return count
end

RegisterServerEvent('SynesiaGoFast:StartMission')
AddEventHandler('SynesiaGoFast:StartMission', function()
    local _source = source
    local policeCount = GetPoliceCount()
    local minPolice = gofast.NbFlicMin or 0
    local timer = gofast.TimerWaitForRun or 0
    local now = os.time()
    
    if GoFastEnCours then
        -- exports['wNotify']:ShowNotification({
        --     title = "Gofast", -- Optionnel
        --     message = "Un GoFast est déjà en cours", -- Obligatoire
        --     duration = 5000, -- Durée en ms (défaut: 5000)
        --     color = "FFFF0000" -- Couleur personnalisée (défaut: vert)
        -- })
        TriggerClientEvent('wNotify:showNotification', source, {
            title = "Gofast",
            message = "Un GoFast est déjà en cours",
            duration = 5000,
            color = "#cea802"
        })
        return
    end
    
    if policeCount < minPolice then
        -- exports['wNotify']:ShowNotification({
        --     title = "Gofast", -- Optionnel
        --     message = "Pas assez de policiers en ville !", -- Obligatoire
        --     duration = 5000, -- Durée en ms (défaut: 5000)
        --     color = "FFFF0000" -- Couleur personnalisée (défaut: vert)
        -- })
        TriggerClientEvent('wNotify:showNotification', source, {
            title = "Gofast",
            message = "Pas assez de policiers en ville !",
            duration = 5000,
            color = "#cea802"
        })
        return
    end
    
    if now - DernierGoFast < timer * 60 then
        local wait = timer - math.floor((now - DernierGoFast) / 60)
        -- TriggerClientEvent('esx:showNotification', _source, '~r~Vous devez attendre encore '..wait..' minutes avant de relancer un GoFast !')
        -- exports['wNotify']:ShowNotification({
        --     title = "Gofast", -- Optionnel
        --     message = '~r~Vous devez attendre encore '..wait..' minutes avant de relancer un GoFast !', -- Obligatoire
        --     duration = 5000, -- Durée en ms (défaut: 5000)
        --     color = "FFFF0000" -- Couleur personnalisée (défaut: vert)
        -- })
        TriggerClientEvent('wNotify:showNotification', source, {
            title = "Gofast",
            message = '~r~Vous devez attendre encore '..wait..' minutes avant de relancer un GoFast !',
            duration = 5000,
            color = "#cea802"
        })
        return
    end
    
    GoFastEnCours = true
    DernierGoFast = now
    TriggerClientEvent('SynesiaGoFast:MissionAccepted', _source)
    -- TriggerClientEvent('esx:showNotification', _source, '~g~GoFast lancé, bonne chance !')
    -- exports['wNotify']:ShowNotification({
    --     title = "Gofast", -- Optionnel
    --     message = "GoFast lancé, bonne chance !", -- Obligatoire
    --     duration = 5000, -- Durée en ms (défaut: 5000)
    --     color = "FF00FF00" -- Couleur personnalisée (défaut: vert)
    --     })
    TriggerClientEvent('wNotify:showNotification', source, {
            title = "Gofast",
            message = "GoFast lancé, bonne chance !",
            duration = 5000,
            color = "#cea802"
        })
    -- Notifier les policiers
    for _,playerId in ipairs(ESX.GetPlayers()) do
        local xP = ESX.GetPlayerFromId(playerId)
        if xP.job and xP.job.name == 'police' then
            TriggerClientEvent('ox_lib:notify', playerId, {
                title = 'Central',
                description = 'Un GoFast est en cours !',
                type = 'warning',
                duration = 5000
            })
        end
    end
end)

-- Event pour la fin de mission
RegisterServerEvent('SynesiaGoFast:MissionCompleted')
AddEventHandler('SynesiaGoFast:MissionCompleted', function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    
    if xPlayer then
        -- Récompenser le joueur (à adapter selon vos besoins)
        local reward = gofast.MoneyReward
        xPlayer.addAccountMoney(gofast.MoneyType, reward)
        -- exports['wNotify']:ShowNotification({
        --     title = "Gofast", -- Optionnel
        --     message = '~g~Vous avez reçu $'..reward..' d\'argent sale pour la livraison !', -- Obligatoire
        --     duration = 5000, -- Durée en ms (défaut: 5000)
        --     color = "FF00FF00" -- Couleur personnalisée (défaut: vert)
        -- })
        TriggerClientEvent('wNotify:showNotification', source, {
            title = "Gofast",
            message = '~g~Vous avez reçu $'..reward..' d\'argent sale pour la livraison !',
            duration = 5000,
            color = "#cea802"
        })
    end
    
    GoFastEnCours = false
    
    -- Notifier les policiers que le GoFast est terminé
    for _,playerId in ipairs(ESX.GetPlayers()) do
        local xP = ESX.GetPlayerFromId(playerId)
        if xP.job and xP.job.name == 'police' then
        --     exports['wNotify']:ShowNotification({
        --     title = "Gofast", -- Optionnel
        --     message = 'Le GoFast est terminé.', -- Obligatoire
        --     duration = 5000, -- Durée en ms (défaut: 5000)
        --     color = "FF00FF00" -- Couleur personnalisée (défaut: vert)
        -- })
        TriggerClientEvent('wNotify:showNotification', source, {
            title = "Gofast",
            message = "Le GoFast est terminé.",
            duration = 5000,
            color = "#cea802"
        })
        end
    end
end)

-- Reset le GoFast en cas de déconnexion du joueur
AddEventHandler('playerDropped', function()
    -- Si le joueur qui a lancé le GoFast se déconnecte, on reset
    GoFastEnCours = false
end)