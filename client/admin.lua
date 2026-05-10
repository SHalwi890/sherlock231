-- ==========================================
-- SH-CRAFTING | Client Admin (QBCore)
-- ==========================================

local QBCore = exports['qb-core']:GetCoreObject()

-- ==========================================
-- OPEN ADMIN PANEL
-- ==========================================

RegisterNetEvent('sh-crafting:client:openAdmin', function()
    QBCore.Functions.TriggerCallback('sh-crafting:server:getAdminData', function(data)
        if not data then
            QBCore.Functions.Notify('Access denied!', 'error')
            return
        end

        SendNUIMessage({
            action = 'openAdmin',
            data = data,
        })
        SetNuiFocus(true, true)
    end)
end)
