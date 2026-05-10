-- ==========================================
-- SH-CRAFTING | Client Bench Placement (QBCore)
-- ==========================================

local QBCore = exports['qb-core']:GetCoreObject()
local placedBenches = {}
local isPlacing = false
local placementObject = nil
local currentBenchType = 'standard'

-- ==========================================
-- LOAD ALL BENCHES ON JOIN
-- ==========================================

CreateThread(function()
    Wait(2000)
    QBCore.Functions.TriggerCallback('sh-crafting:server:getAllBenches', function(benches)
        if benches then
            for _, bench in ipairs(benches) do
                SpawnBench(bench.bench_id, bench.bench_type, vector3(bench.coords_x, bench.coords_y, bench.coords_z), bench.heading)
            end
        end
    end)
end)

-- ==========================================
-- SPAWN BENCH IN WORLD
-- ==========================================

function SpawnBench(benchId, benchType, coords, heading)
    local benchConfig = Config.BenchTypes[benchType]
    if not benchConfig then return end

    local model = joaat(benchConfig.Model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end

    local obj = CreateObject(model, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(obj, heading)
    FreezeEntityPosition(obj, true)
    PlaceObjectOnGroundProperly(obj)

    placedBenches[benchId] = {
        object = obj,
        benchType = benchType,
        coords = coords,
        heading = heading,
    }

    exports['qb-target']:AddTargetEntity(obj, {
        options = {
            {
                type = 'client',
                event = 'sh-crafting:client:openBench',
                icon = 'fa-solid fa-hammer',
                label = 'Open ' .. benchConfig.Label,
                benchId = benchId,
                benchType = benchType,
            },
            {
                type = 'client',
                event = 'sh-crafting:client:pickupBench',
                icon = 'fa-solid fa-hand',
                label = 'Pick Up Bench',
                benchId = benchId,
                canInteract = function()
                    return Config.Bench.PickupEnabled
                end,
            },
        },
        distance = Config.Bench.InteractionDistance,
    })

    if Config.Debug then
        print('[SH-Crafting] Spawned bench: ' .. benchId .. ' at ' .. tostring(coords))
    end
end

-- ==========================================
-- BENCH PLACEMENT MODE
-- ==========================================

function StartBenchPlacement(benchType)
    if isPlacing then return end
    isPlacing = true
    currentBenchType = benchType

    local benchConfig = Config.BenchTypes[benchType]
    if not benchConfig then
        isPlacing = false
        return
    end

    local model = joaat(benchConfig.Model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end

    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    placementObject = CreateObject(model, playerCoords.x, playerCoords.y, playerCoords.z, false, false, false)
    SetEntityAlpha(placementObject, 150, false)
    SetEntityCollision(placementObject, false, false)
    FreezeEntityPosition(placementObject, true)

    QBCore.Functions.Notify('Left Click: Place | Right Click: Cancel | Scroll: Rotate', 'primary')

    local heading = 0.0

    CreateThread(function()
        while isPlacing do
            Wait(0)

            local hit, endCoords, surfaceNormal, entityHit = RaycastFromCamera(Config.Bench.PlacementRange)

            if hit then
                SetEntityCoords(placementObject, endCoords.x, endCoords.y, endCoords.z, false, false, false, false)
                SetEntityHeading(placementObject, heading)
                PlaceObjectOnGroundProperly(placementObject)
            end

            -- Scroll to rotate
            if IsControlPressed(0, 14) then -- Scroll up
                heading = heading + 2.0
                if heading > 360.0 then heading = heading - 360.0 end
            end
            if IsControlPressed(0, 15) then -- Scroll down
                heading = heading - 2.0
                if heading < 0.0 then heading = heading + 360.0 end
            end

            -- Left click to place
            if IsControlJustPressed(0, 24) then
                local finalCoords = GetEntityCoords(placementObject)
                local finalHeading = GetEntityHeading(placementObject)

                QBCore.Functions.TriggerCallback('sh-crafting:server:placeBench', function(benchId)
                    if benchId then
                        DeleteEntity(placementObject)
                        placementObject = nil
                        isPlacing = false

                        SpawnBench(benchId, currentBenchType, finalCoords, finalHeading)
                        TriggerServerEvent('sh-crafting:server:syncBench', benchId, currentBenchType, finalCoords, finalHeading)
                    else
                        QBCore.Functions.Notify('Failed to place bench!', 'error')
                    end
                end, currentBenchType, finalCoords, finalHeading)
                break
            end

            -- Right click to cancel
            if IsControlJustPressed(0, 25) then
                CancelPlacement()
                break
            end

            DrawMarker(28, GetEntityCoords(placementObject).x, GetEntityCoords(placementObject).y, GetEntityCoords(placementObject).z + 1.5, 0, 0, 0, 0, 0, 0, 0.3, 0.3, 0.3, 0, 188, 212, 200, true, false, 2, false, nil, nil, false)
        end
    end)
end

function CancelPlacement()
    if placementObject and DoesEntityExist(placementObject) then
        DeleteEntity(placementObject)
    end
    placementObject = nil
    isPlacing = false
    QBCore.Functions.Notify('Placement cancelled', 'error')
end

-- ==========================================
-- RAYCAST FROM CAMERA
-- ==========================================

function RaycastFromCamera(distance)
    local camRot = GetGameplayCamRot(2)
    local camPos = GetGameplayCamCoord()

    local dir = RotationToDirection(camRot)
    local dest = vector3(
        camPos.x + dir.x * distance,
        camPos.y + dir.y * distance,
        camPos.z + dir.z * distance
    )

    local ray = StartShapeTestRay(camPos.x, camPos.y, camPos.z, dest.x, dest.y, dest.z, 17, PlayerPedId(), 0)
    local _, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(ray)

    return hit == 1, endCoords, surfaceNormal, entityHit
end

function RotationToDirection(rotation)
    local adjustedRotation = {
        x = (math.pi / 180) * rotation.x,
        y = (math.pi / 180) * rotation.y,
        z = (math.pi / 180) * rotation.z,
    }
    local direction = {
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        z = math.sin(adjustedRotation.x),
    }
    return direction
end

-- ==========================================
-- OPEN BENCH
-- ==========================================

RegisterNetEvent('sh-crafting:client:openBench', function(data)
    local benchId = data.benchId
    local benchType = data.benchType

    QBCore.Functions.TriggerCallback('sh-crafting:server:getPlayerInfo', function(playerInfo)
        if not playerInfo then return end

        QBCore.Functions.TriggerCallback('sh-crafting:server:getRecipes', function(recipes)
            local benchConfig = Config.BenchTypes[benchType]

            SendNUIMessage({
                action = 'openCrafting',
                data = {
                    benchId = benchId,
                    benchType = benchType,
                    benchLabel = benchConfig and benchConfig.Label or 'Workbench',
                    benchIcon = benchConfig and benchConfig.Icon or 'fa-solid fa-hammer',
                    playerInfo = playerInfo,
                    recipes = recipes,
                    categories = Config.Categories,
                    uiColors = Config.UI,
                    queueMax = Config.Queue.MaxQueueSize,
                },
            })
            SetNuiFocus(true, true)
        end, benchType)
    end)
end)

-- ==========================================
-- PICK UP BENCH
-- ==========================================

RegisterNetEvent('sh-crafting:client:pickupBench', function(data)
    local benchId = data.benchId

    QBCore.Functions.TriggerCallback('sh-crafting:server:pickupBench', function(success)
        if success and placedBenches[benchId] then
            local benchData = placedBenches[benchId]
            if benchData.object and DoesEntityExist(benchData.object) then
                DeleteEntity(benchData.object)
            end
            placedBenches[benchId] = nil
            TriggerServerEvent('sh-crafting:server:syncRemoveBench', benchId)
        end
    end, benchId)
end)

-- ==========================================
-- REMOVE BENCH (FROM SERVER)
-- ==========================================

RegisterNetEvent('sh-crafting:client:removeBench', function(benchId)
    if placedBenches[benchId] then
        local benchData = placedBenches[benchId]
        if benchData.object and DoesEntityExist(benchData.object) then
            DeleteEntity(benchData.object)
        end
        placedBenches[benchId] = nil
    end
end)

-- ==========================================
-- SYNC BENCH PLACEMENT (FROM OTHER PLAYERS)
-- ==========================================

RegisterNetEvent('sh-crafting:client:syncBenchPlaced', function(benchId, benchType, coords, heading)
    if not placedBenches[benchId] then
        SpawnBench(benchId, benchType, coords, heading)
    end
end)

RegisterNetEvent('sh-crafting:client:syncBenchRemoved', function(benchId)
    if placedBenches[benchId] then
        local benchData = placedBenches[benchId]
        if benchData.object and DoesEntityExist(benchData.object) then
            DeleteEntity(benchData.object)
        end
        placedBenches[benchId] = nil
    end
end)

-- ==========================================
-- CLEANUP
-- ==========================================

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for benchId, benchData in pairs(placedBenches) do
        if benchData.object and DoesEntityExist(benchData.object) then
            DeleteEntity(benchData.object)
        end
    end
    placedBenches = {}
    if isPlacing then
        CancelPlacement()
    end
end)
