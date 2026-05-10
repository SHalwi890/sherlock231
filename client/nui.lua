-- ==========================================
-- SH-CRAFTING | Client NUI Callbacks (QBCore)
-- ==========================================

local QBCore = exports['qb-core']:GetCoreObject()

-- ==========================================
-- CLOSE UI
-- ==========================================

RegisterNUICallback('closeUI', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

-- ==========================================
-- PURCHASE BENCH
-- ==========================================

RegisterNUICallback('purchaseBench', function(_, cb)
    TriggerServerEvent('sh-crafting:server:purchaseBench')
    cb('ok')
end)

-- ==========================================
-- CRAFT ITEM
-- ==========================================

RegisterNUICallback('craftItem', function(data, cb)
    QBCore.Functions.TriggerCallback('sh-crafting:server:craftItem', function(result)
        cb(result)
    end, data.recipeId, data.benchId)
end)

-- ==========================================
-- CANCEL CRAFT
-- ==========================================

RegisterNUICallback('cancelCraft', function(data, cb)
    TriggerServerEvent('sh-crafting:server:cancelCraft', data.recipeId)
    cb('ok')
end)

-- ==========================================
-- REFRESH RECIPES
-- ==========================================

RegisterNUICallback('refreshRecipes', function(data, cb)
    QBCore.Functions.TriggerCallback('sh-crafting:server:getRecipes', function(recipes)
        cb(recipes)
    end, data.benchType)
end)

-- ==========================================
-- REFRESH PLAYER INFO
-- ==========================================

RegisterNUICallback('refreshPlayerInfo', function(_, cb)
    QBCore.Functions.TriggerCallback('sh-crafting:server:getPlayerInfo', function(info)
        cb(info)
    end)
end)

-- ==========================================
-- GET QUEUE
-- ==========================================

RegisterNUICallback('getQueue', function(_, cb)
    QBCore.Functions.TriggerCallback('sh-crafting:server:getQueue', function(queue)
        cb(queue)
    end)
end)

-- ==========================================
-- ADMIN CALLBACKS
-- ==========================================

RegisterNUICallback('getAdminData', function(_, cb)
    QBCore.Functions.TriggerCallback('sh-crafting:server:getAdminData', function(data)
        cb(data)
    end)
end)

RegisterNUICallback('setXPMode', function(data, cb)
    TriggerServerEvent('sh-crafting:server:setXPMode', data.mode)
    cb('ok')
end)

RegisterNUICallback('toggleCrafting', function(data, cb)
    TriggerServerEvent('sh-crafting:server:toggleCrafting', data.enabled)
    cb('ok')
end)

RegisterNUICallback('setPlayerLevel', function(data, cb)
    TriggerServerEvent('sh-crafting:server:setPlayerLevel', data.citizenid, data.level)
    cb('ok')
end)

RegisterNUICallback('setPlayerXP', function(data, cb)
    TriggerServerEvent('sh-crafting:server:setPlayerXP', data.citizenid, data.xp)
    cb('ok')
end)

RegisterNUICallback('deleteBench', function(data, cb)
    TriggerServerEvent('sh-crafting:server:deleteBench', data.benchId)
    cb('ok')
end)

RegisterNUICallback('teleportToBench', function(data, cb)
    TriggerServerEvent('sh-crafting:server:teleportToBench', data.benchId)
    cb('ok')
end)

RegisterNUICallback('resetPlayer', function(data, cb)
    TriggerServerEvent('sh-crafting:server:resetPlayer', data.citizenid)
    cb('ok')
end)
