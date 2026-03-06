ESX = exports["es_extended"]:getSharedObject()

local GoFastEnCours = false
local BlipsGoFast = nil
local GoFastVehicle = nil

Citizen.CreateThread(function()
    local model = GetHashKey("s_m_y_dealer_01")
    RequestModel(model)
    while not HasModelLoaded(model) do Citizen.Wait(10) end
    local pnj = CreatePed(4, model, 28.2102, -2669.3489, 12.0450 - 1, 186.7438, false, true)
    FreezeEntityPosition(pnj, true)
    SetBlockingOfNonTemporaryEvents(pnj, true)
    TaskStartScenarioInPlace(pnj, "WORLD_HUMAN_AA_SMOKE", 0, false)
    SetEntityInvincible(pnj, true)
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        local dist = #(coords - vector3(28.2102, -2669.3489, 12.0450))
        if dist < 2.0 then
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour parler au GoFast")
            if IsControlJustPressed(0, 38) then
                TriggerServerEvent("SynesiaGoFast:StartMission")
            end
        else
            Citizen.Wait(500)
        end
    end
end)

RegisterNetEvent("SynesiaGoFast:MissionAccepted")
AddEventHandler("SynesiaGoFast:MissionAccepted", function()
    if GoFastEnCours then return end
    GoFastEnCours = true
    SpawnGoFastVehicule()
end)

function SpawnGoFastVehicule()
    local vehList = gofast.Vehicule
    local model = vehList[math.random(1, #vehList)]
    local spawnCoords = vector3(34.0, -2668.29, 6.0)
    local heading = 353.13
    
    RequestModel(model)
    while not HasModelLoaded(model) do 
        Citizen.Wait(10) 
    end
    
    GoFastVehicle = CreateVehicle(GetHashKey(model), spawnCoords.x, spawnCoords.y, spawnCoords.z, heading, true, false)
    
    local timeout = 0
    while not DoesEntityExist(GoFastVehicle) and timeout < 100 do
        Citizen.Wait(50)
        timeout = timeout + 1
    end
    
    if DoesEntityExist(GoFastVehicle) then
        SetVehicleModKit(GoFastVehicle, 0)
        SetVehicleMod(GoFastVehicle, 11, 3, true) -- Engine
        SetVehicleMod(GoFastVehicle, 12, 2, true) -- Brakes
        SetVehicleMod(GoFastVehicle, 13, 2, true) -- Transmission
        ToggleVehicleMod(GoFastVehicle, 18, true)  -- Turbo
        SetVehicleMod(GoFastVehicle, 15, 3, false) -- Suspension
        SetVehicleWindowTint(GoFastVehicle, 2)
        SetVehicleNumberPlateText(GoFastVehicle, "GOFAST")
        SetVehicleEnginePowerMultiplier(GoFastVehicle, 20.0)
        
        TaskWarpPedIntoVehicle(PlayerPedId(), GoFastVehicle, -1)
        
        SetModelAsNoLongerNeeded(model)
    else
        ESX.ShowNotification("Erreur lors de la création du véhicule, réessayez.")
        -- exports['wNotify']:ShowNotification({
        --     title = "Gofast", -- Optionnel
        --     message = "Erreur, contactez le staff", -- Obligatoire
        --     duration = 5000, -- Durée en ms (défaut: 5000)
        --     color = "FFFF0000" -- Couleur personnalisée (défaut: vert)
        -- })
        GoFastEnCours = false
        return
    end

    local points = gofast.PVente
    local dest = points[math.random(1, #points)]
    
    if BlipsGoFast then
        RemoveBlip(BlipsGoFast)
    end
    
    SetWaypointOff()
    
    Citizen.Wait(500)
    
    BlipsGoFast = AddBlipForCoord(dest.x, dest.y, dest.z)
    SetBlipSprite(BlipsGoFast, 1)
    SetBlipColour(BlipsGoFast, 81) -- 81 = Jaune orangé
    SetBlipScale(BlipsGoFast, 1.0)
    SetBlipRoute(BlipsGoFast, true)
    SetBlipRouteColour(BlipsGoFast, 81) 
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Livraison GoFast")
    EndTextCommandSetBlipName(BlipsGoFast)
    ESX.ShowNotification("Vas livrer le véhicule à la destination marquée sur la carte.")
    
    Citizen.CreateThread(function()
        while GoFastEnCours do
            Citizen.Wait(1000)
            local playerCoords = GetEntityCoords(PlayerPedId())
            local distance = #(playerCoords - vector3(dest.x, dest.y, dest.z))
            
            if distance < 10.0 then
                -- Arrivé à destination
                GoFastEnCours = false
                if BlipsGoFast then
                    RemoveBlip(BlipsGoFast)
                    BlipsGoFast = nil
                end
                if DoesEntityExist(GoFastVehicle) then
                    DeleteVehicle(GoFastVehicle)
                    GoFastVehicle = nil
                end
                TriggerServerEvent("SynesiaGoFast:MissionCompleted")
                ESX.ShowNotification("Livraison terminée")
                -- exports['wNotify']:ShowNotification({
                --     title = "Gofast", -- Optionnel
                --     message = "Livraison terminée !", -- Obligatoire
                --     duration = 5000, -- Durée en ms (défaut: 5000)
                --     color = "#cea802" -- Couleur personnalisée (défaut: vert)
                -- })
                break
            end
        end
    end)
end

AddEventHandler('onResourceStop', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    if BlipsGoFast then
        RemoveBlip(BlipsGoFast)
    end
    if DoesEntityExist(GoFastVehicle) then
        DeleteVehicle(GoFastVehicle)
    end
end)