-- ==========================================
-- SH-CRAFTING | Server Admin (QBCore)
-- ==========================================

local QBCore = exports['qb-core']:GetCoreObject()

-- ==========================================
-- ADMIN PANEL DATA
-- ==========================================

QBCore.Functions.CreateCallback('sh-crafting:server:getAdminData', function(source, cb)
    if not IsAdmin(source) then cb(nil) return end

    local benches = MySQL.query.await('SELECT * FROM sh_crafting_benches WHERE is_active = 1')
    local players = MySQL.query.await('SELECT * FROM sh_crafting_players ORDER BY level DESC')

    local settings = MySQL.query.await('SELECT * FROM sh_crafting_settings')
    local settingsMap = {}
    if settings then
        for _, row in ipairs(settings) do
            settingsMap[row.key] = row.value
        end
    end

    local history = MySQL.query.await([[
        SELECT h.*, p.level 
        FROM sh_crafting_history h 
        LEFT JOIN sh_crafting_players p ON h.citizenid = p.citizenid 
        ORDER BY h.crafted_at DESC 
        LIMIT 50
    ]])

    local totalCrafted = MySQL.scalar.await('SELECT COALESCE(SUM(total_crafted), 0) FROM sh_crafting_players')
    local totalPlayers = MySQL.scalar.await('SELECT COUNT(*) FROM sh_crafting_players')
    local totalBenches = MySQL.scalar.await('SELECT COUNT(*) FROM sh_crafting_benches WHERE is_active = 1')
    local avgLevel = MySQL.scalar.await('SELECT COALESCE(AVG(level), 0) FROM sh_crafting_players')

    cb({
        benches = benches or {},
        players = players or {},
        settings = settingsMap,
        history = history or {},
        stats = {
            totalCrafted = totalCrafted or 0,
            totalPlayers = totalPlayers or 0,
            totalBenches = totalBenches or 0,
            avgLevel = math.floor(avgLevel or 0),
        },
        xpModes = Config.XPModes,
        benchTypes = Config.BenchTypes,
    })
end)

-- ==========================================
-- SET XP MODE
-- ==========================================

RegisterNetEvent('sh-crafting:server:setXPMode', function(mode)
    local source = source
    if not IsAdmin(source) then return end

    if Config.XPModes[mode] then
        MySQL.update.await('UPDATE sh_crafting_settings SET value = ? WHERE `key` = ?', { mode, 'xp_mode' })
        xpMode = mode

        Notify(source, 'XP Mode set to: ' .. Config.XPModes[mode].label, 'success')
        TriggerClientEvent('sh-crafting:client:xpModeChanged', -1, mode, Config.XPModes[mode].label)

        if Config.Debug then
            print('[SH-Crafting] Admin ' .. GetPlayerName(source) .. ' set XP mode to: ' .. mode)
        end
    end
end)

-- ==========================================
-- TOGGLE CRAFTING
-- ==========================================

RegisterNetEvent('sh-crafting:server:toggleCrafting', function(enabled)
    local source = source
    if not IsAdmin(source) then return end

    local value = enabled and 'true' or 'false'
    MySQL.update.await('UPDATE sh_crafting_settings SET value = ? WHERE `key` = ?', { value, 'crafting_enabled' })
    craftingEnabled = enabled

    Notify(source, 'Crafting ' .. (enabled and 'enabled' or 'disabled'), 'success')
end)

-- ==========================================
-- EDIT PLAYER LEVEL
-- ==========================================

RegisterNetEvent('sh-crafting:server:setPlayerLevel', function(citizenid, newLevel)
    local source = source
    if not IsAdmin(source) then return end

    newLevel = math.max(1, math.min(newLevel, Config.Levels.MaxLevel))
    MySQL.update.await('UPDATE sh_crafting_players SET level = ?, xp = 0 WHERE citizenid = ?', { newLevel, citizenid })
    Notify(source, 'Player level set to ' .. newLevel, 'success')

    local targetPlayer = QBCore.Functions.GetPlayerByCitizenId(citizenid)
    if targetPlayer then
        Notify(targetPlayer.PlayerData.source, 'Your crafting level has been set to ' .. newLevel .. ' by an admin.', 'primary')
        TriggerClientEvent('sh-crafting:client:updateXP', targetPlayer.PlayerData.source, {
            level = newLevel,
            xp = 0,
            xpNeeded = GetXPForLevel(newLevel + 1),
        })
    end

    if Config.Debug then
        print('[SH-Crafting] Admin ' .. GetPlayerName(source) .. ' set player ' .. citizenid .. ' to level ' .. newLevel)
    end
end)

-- ==========================================
-- EDIT PLAYER XP
-- ==========================================

RegisterNetEvent('sh-crafting:server:setPlayerXP', function(citizenid, newXP)
    local source = source
    if not IsAdmin(source) then return end

    newXP = math.max(0, newXP)
    MySQL.update.await('UPDATE sh_crafting_players SET xp = ? WHERE citizenid = ?', { newXP, citizenid })
    Notify(source, 'Player XP set to ' .. newXP, 'success')
end)

-- ==========================================
-- DELETE BENCH (ADMIN)
-- ==========================================

RegisterNetEvent('sh-crafting:server:deleteBench', function(benchId)
    local source = source
    if not IsAdmin(source) then return end

    MySQL.update.await('UPDATE sh_crafting_benches SET is_active = 0 WHERE bench_id = ?', { benchId })
    TriggerClientEvent('sh-crafting:client:removeBench', -1, benchId)
    Notify(source, 'Bench deleted successfully', 'success')

    if Config.Debug then
        print('[SH-Crafting] Admin ' .. GetPlayerName(source) .. ' deleted bench: ' .. benchId)
    end
end)

-- ==========================================
-- TELEPORT TO BENCH (ADMIN)
-- ==========================================

RegisterNetEvent('sh-crafting:server:teleportToBench', function(benchId)
    local source = source
    if not IsAdmin(source) then return end

    local bench = MySQL.single.await('SELECT * FROM sh_crafting_benches WHERE bench_id = ?', { benchId })
    if bench then
        TriggerClientEvent('sh-crafting:client:teleportToBench', source, {
            x = bench.coords_x,
            y = bench.coords_y,
            z = bench.coords_z,
        })
    end
end)

-- ==========================================
-- RESET PLAYER DATA (ADMIN)
-- ==========================================

RegisterNetEvent('sh-crafting:server:resetPlayer', function(citizenid)
    local source = source
    if not IsAdmin(source) then return end

    MySQL.update.await('UPDATE sh_crafting_players SET level = 1, xp = 0, total_crafted = 0 WHERE citizenid = ?', { citizenid })
    Notify(source, 'Player data has been reset', 'success')

    if Config.Debug then
        print('[SH-Crafting] Admin ' .. GetPlayerName(source) .. ' reset player: ' .. citizenid)
    end
end)

-- ==========================================
-- ADMIN COMMAND
-- ==========================================

RegisterCommand(Config.Admin.Command, function(source)
    if source == 0 then
        print('[SH-Crafting] This command can only be used in-game')
        return
    end

    if not IsAdmin(source) then
        Notify(source, 'You do not have permission to use this command.', 'error')
        return
    end

    TriggerClientEvent('sh-crafting:client:openAdmin', source)
end, false)
