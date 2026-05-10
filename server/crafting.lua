-- ==========================================
-- SH-CRAFTING | Server Crafting Logic (QBCore)
-- ==========================================

local QBCore = exports['qb-core']:GetCoreObject()
local craftingQueues = {}

-- ==========================================
-- CRAFT ITEM
-- ==========================================

QBCore.Functions.CreateCallback('sh-crafting:server:craftItem', function(source, cb, recipeId, benchId)
    local citizenid = GetIdentifier(source)
    if not citizenid then cb({ success = false, message = 'Player not found' }) return end

    local recipe = nil
    for _, r in ipairs(Config.Recipes) do
        if r.id == recipeId then
            recipe = r
            break
        end
    end

    if not recipe then
        cb({ success = false, message = 'Recipe not found' })
        return
    end

    local playerData = GetPlayerData(citizenid)

    if playerData.level < recipe.requiredLevel then
        Notify(source, 'You need level ' .. recipe.requiredLevel .. ' to craft this!', 'error')
        cb({ success = false, message = 'Level too low' })
        return
    end

    for _, ing in ipairs(recipe.ingredients) do
        if not HasItem(source, ing.item, ing.amount) then
            Notify(source, 'Missing ingredient: ' .. ing.label, 'error')
            cb({ success = false, message = 'Missing ingredients' })
            return
        end
    end

    if not craftingQueues[citizenid] then
        craftingQueues[citizenid] = {}
    end

    if #craftingQueues[citizenid] >= Config.Queue.MaxQueueSize then
        Notify(source, 'Crafting queue is full! (Max: ' .. Config.Queue.MaxQueueSize .. ')', 'error')
        cb({ success = false, message = 'Queue full' })
        return
    end

    for _, ing in ipairs(recipe.ingredients) do
        RemoveItem(source, ing.item, ing.amount)
    end

    local queueItem = {
        recipeId = recipeId,
        recipeName = recipe.name,
        startTime = os.time(),
        duration = recipe.duration,
        completed = false,
    }
    table.insert(craftingQueues[citizenid], queueItem)

    Notify(source, 'Crafting ' .. recipe.name .. '...', 'primary')

    CreateThread(function()
        Wait(recipe.duration * 1000)

        GiveItem(source, recipe.item, recipe.amount)

        local xpEarned = math.floor(recipe.xp * GetXPMultiplier())
        AddXP(source, citizenid, xpEarned)

        MySQL.update.await('UPDATE sh_crafting_players SET total_crafted = total_crafted + 1 WHERE citizenid = ?', { citizenid })

        MySQL.insert.await('INSERT INTO sh_crafting_history (citizenid, recipe_id, bench_id, xp_earned) VALUES (?, ?, ?, ?)', {
            citizenid, recipeId, benchId, xpEarned,
        })

        if craftingQueues[citizenid] then
            for i, qi in ipairs(craftingQueues[citizenid]) do
                if qi.recipeId == recipeId and not qi.completed then
                    qi.completed = true
                    table.remove(craftingQueues[citizenid], i)
                    break
                end
            end
        end

        Notify(source, recipe.name .. ' crafted! (+' .. xpEarned .. ' XP)', 'success')

        TriggerClientEvent('sh-crafting:client:craftComplete', source, {
            recipeId = recipeId,
            recipeName = recipe.name,
            xpEarned = xpEarned,
        })
    end)

    cb({
        success = true,
        message = 'Crafting started',
        duration = recipe.duration,
        queuePosition = #craftingQueues[citizenid],
    })
end)

-- ==========================================
-- XP & LEVELING
-- ==========================================

function AddXP(source, citizenid, amount)
    local playerData = GetPlayerData(citizenid)
    local newXP = playerData.xp + amount
    local currentLevel = playerData.level
    local newLevel = currentLevel

    while newLevel < Config.Levels.MaxLevel do
        local xpNeeded = GetXPForLevel(newLevel + 1)
        if newXP >= xpNeeded then
            newXP = newXP - xpNeeded
            newLevel = newLevel + 1

            if Config.Levels.Rewards[newLevel] then
                local reward = Config.Levels.Rewards[newLevel]
                if reward.type == 'money' then
                    GiveMoney(source, reward.amount)
                    Notify(source, 'Level ' .. newLevel .. ' Reward: ' .. reward.label, 'success')
                elseif reward.type == 'item' then
                    GiveItem(source, reward.item, reward.amount)
                    Notify(source, 'Level ' .. newLevel .. ' Reward: ' .. reward.label, 'success')
                end
            end
        else
            break
        end
    end

    MySQL.update.await('UPDATE sh_crafting_players SET level = ?, xp = ? WHERE citizenid = ?', {
        newLevel, newXP, citizenid,
    })

    if newLevel > currentLevel then
        Notify(source, 'Level Up! You are now level ' .. newLevel .. '!', 'success')
        TriggerClientEvent('sh-crafting:client:levelUp', source, {
            oldLevel = currentLevel,
            newLevel = newLevel,
            xp = newXP,
            xpNeeded = GetXPForLevel(newLevel + 1),
        })
    end

    TriggerClientEvent('sh-crafting:client:updateXP', source, {
        level = newLevel,
        xp = newXP,
        xpNeeded = GetXPForLevel(newLevel + 1),
    })
end

-- ==========================================
-- GET QUEUE
-- ==========================================

QBCore.Functions.CreateCallback('sh-crafting:server:getQueue', function(source, cb)
    local citizenid = GetIdentifier(source)
    if not citizenid then cb({}) return end
    cb(craftingQueues[citizenid] or {})
end)

-- ==========================================
-- CANCEL CRAFT
-- ==========================================

RegisterNetEvent('sh-crafting:server:cancelCraft', function(recipeId)
    local source = source
    local citizenid = GetIdentifier(source)
    if not citizenid then return end

    if craftingQueues[citizenid] then
        for i, qi in ipairs(craftingQueues[citizenid]) do
            if qi.recipeId == recipeId and not qi.completed then
                for _, recipe in ipairs(Config.Recipes) do
                    if recipe.id == recipeId then
                        for _, ing in ipairs(recipe.ingredients) do
                            GiveItem(source, ing.item, ing.amount)
                        end
                        break
                    end
                end
                table.remove(craftingQueues[citizenid], i)
                Notify(source, 'Crafting cancelled. Ingredients refunded.', 'primary')
                break
            end
        end
    end
end)

-- ==========================================
-- CLEANUP ON DISCONNECT
-- ==========================================

AddEventHandler('playerDropped', function()
    local source = source
    local citizenid = GetIdentifier(source)
    if citizenid and craftingQueues[citizenid] then
        craftingQueues[citizenid] = nil
    end
end)
