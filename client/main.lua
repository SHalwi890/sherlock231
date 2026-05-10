-- ==========================================
-- SH-CRAFTING | Client Main (QBCore)
-- ==========================================

local QBCore = exports['qb-core']:GetCoreObject()
local vendorPed = nil
local vendorBlip = nil

-- ==========================================
-- VENDOR SETUP
-- ==========================================

CreateThread(function()
    if Config.Vendor.Blip.Enable then
        vendorBlip = AddBlipForCoord(Config.Vendor.Coords.x, Config.Vendor.Coords.y, Config.Vendor.Coords.z)
        SetBlipSprite(vendorBlip, Config.Vendor.Blip.Sprite)
        SetBlipDisplay(vendorBlip, 4)
        SetBlipScale(vendorBlip, Config.Vendor.Blip.Scale)
        SetBlipColour(vendorBlip, Config.Vendor.Blip.Color)
        SetBlipAsShortRange(vendorBlip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(Config.Vendor.Blip.Label)
        EndTextCommandSetBlipName(vendorBlip)
    end

    local model = joaat(Config.Vendor.Model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end

    vendorPed = CreatePed(0, model, Config.Vendor.Coords.x, Config.Vendor.Coords.y, Config.Vendor.Coords.z - 1.0, Config.Vendor.Coords.w, false, true)
    SetEntityHeading(vendorPed, Config.Vendor.Coords.w)
    FreezeEntityPosition(vendorPed, true)
    SetEntityInvincible(vendorPed, true)
    SetBlockingOfNonTemporaryEvents(vendorPed, true)

    exports['qb-target']:AddTargetEntity(vendorPed, {
        options = {
            {
                type = 'client',
                event = 'sh-crafting:client:openVendor',
                icon = 'fa-solid fa-hammer',
                label = 'Crafting Vendor',
            },
        },
        distance = 2.5,
    })
end)

-- ==========================================
-- VENDOR MENU
-- ==========================================

RegisterNetEvent('sh-crafting:client:openVendor', function()
    local benchTypes = {}
    for typeId, benchType in pairs(Config.BenchTypes) do
        table.insert(benchTypes, {
            id = typeId,
            label = benchType.Label,
            description = benchType.Description,
            icon = benchType.Icon,
            requiredLevel = benchType.RequiredLevel,
        })
    end

    SendNUIMessage({
        action = 'openVendor',
        data = {
            price = Config.Vendor.Price,
            benchTypes = benchTypes,
        },
    })
    SetNuiFocus(true, true)
end)

-- ==========================================
-- USE BENCH ITEM FROM INVENTORY
-- ==========================================

RegisterNetEvent('sh-crafting:client:useBenchItem', function()
    StartBenchPlacement('standard')
end)

-- ==========================================
-- SERVER EVENT HANDLERS
-- ==========================================

RegisterNetEvent('sh-crafting:client:craftComplete', function(data)
    SendNUIMessage({
        action = 'craftComplete',
        data = data,
    })
end)

RegisterNetEvent('sh-crafting:client:levelUp', function(data)
    SendNUIMessage({
        action = 'levelUp',
        data = data,
    })
    PlaySoundFrontend(-1, 'RANK_UP', 'HUD_AWARDS', false)
end)

RegisterNetEvent('sh-crafting:client:updateXP', function(data)
    SendNUIMessage({
        action = 'updateXP',
        data = data,
    })
end)

RegisterNetEvent('sh-crafting:client:xpModeChanged', function(mode, label)
    QBCore.Functions.Notify('XP Mode changed to: ' .. label, 'primary')
end)

RegisterNetEvent('sh-crafting:client:teleportToBench', function(coords)
    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false, true)
    QBCore.Functions.Notify('Teleported to bench', 'primary')
end)

-- ==========================================
-- CLEANUP
-- ==========================================

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if vendorPed and DoesEntityExist(vendorPed) then
        DeleteEntity(vendorPed)
    end
    if vendorBlip then
        RemoveBlip(vendorBlip)
    end
end)
