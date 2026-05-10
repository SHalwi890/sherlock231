-- ==========================================
-- SH-CRAFTING | Server Main (QBCore)
-- ==========================================

local QBCore = exports['qb-core']:GetCoreObject()
local xpMode = 'normal'
local craftingEnabled = true

-- Load settings from database
CreateThread(function()
    local settings = MySQL.query.await('SELECT * FROM sh_crafting_settings')
    if settings then
        for _, row in ipairs(settings) do
            if row.key == 'xp_mode' then
                xpMode = row.value
            elseif row.key == 'crafting_enabled' then
                craftingEnabled = row.value == 'true'
            end
        end
    end
    if Config.Debug then
        print('[SH-Crafting] Server initialized | XP Mode: ' .. xpMode)
    end
end)

-- ==========================================
-- HELPER FUNCTIONS
-- ==========================================

function GetIdentifier(source)
    local Player = QBCore.Functions.GetPlayer(source)
    return Player and Player.PlayerData.citizenid or nil
end

function GetPlayerName(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        return Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname
    end
    return 'Unknown'
end

function GiveMoney(source, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        Player.Functions.AddMoney('cash', amount)
    end
end

function RemoveMoney(source, amount, moneyType)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        return Player.Functions.RemoveMoney(moneyType or 'cash', amount)
    end
    return false
end

function GiveItem(source, item, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        Player.Functions.AddItem(item, amount)
        TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[item], 'add', amount)
    end
end

function RemoveItem(source, item, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        Player.Functions.RemoveItem(item, amount)
        TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[item], 'remove', amount)
    end
end

function HasItem(source, item, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        local playerItem = Player.Functions.GetItemByName(item)
        return playerItem and playerItem.amount >= amount
    end
    return false
end

function IsAdmin(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        local group = QBCore.Functions.GetPermission(source)
        for _, allowedGroup in ipairs(Config.Admin.AllowedGroups) do
            if group == allowedGroup then
                return true
            end
        end
    end
    return IsPlayerAceAllowed(source, 'sh-crafting.admin')
end

function Notify(source, msg, nType)
    TriggerClientEvent('QBCore:Notify', source, msg, nType or 'primary', Config.NotifyDuration)
end

-- ==========================================
-- PLAYER DATA
-- ==========================================

function GetPlayerData(citizenid)
    local result = MySQL.single.await('SELECT * FROM sh_crafting_players WHERE citizenid = ?', { citizenid })
    if not result then
        MySQL.insert.await('INSERT INTO sh_crafting_players (citizenid) VALUES (?)', { citizenid })
        return { citizenid = citizenid, level = 1, xp = 0, total_crafted = 0 }
    end
    return result
end

function GetXPForLevel(level)
    return math.floor(Config.Levels.BaseXP * (Config.Levels.Multiplier ^ (level - 1)))
end

function GetXPMode()
    return xpMode
end

function GetXPMultiplier()
    return Config.XPModes[xpMode] and Config.XPModes[xpMode].multiplier or 1.0
end

-- ==========================================
-- VENDOR: PURCHASE BENCH
-- ==========================================

RegisterNetEvent('sh-crafting:server:purchaseBench', function()
    local source = source
    local citizenid = GetIdentifier(source)
    if not citizenid then return end

    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end

    local price = Config.Vendor.Price
    if Player.PlayerData.money.cash >= price then
        Player.Functions.RemoveMoney('cash', price)
        Player.Functions.AddItem(Config.BenchItem, 1)
        TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[Config.BenchItem], 'add', 1)
        Notify(source, 'Crafting bench purchased!', 'success')
    else
        Notify(source, 'Not enough money! Need $' .. price, 'error')
    end
end)

-- ==========================================
-- PLAYER INFO CALLBACK
-- ==========================================

QBCore.Functions.CreateCallback('sh-crafting:server:getPlayerInfo', function(source, cb)
    local citizenid = GetIdentifier(source)
    if not citizenid then cb(nil) return end

    local playerData = GetPlayerData(citizenid)
    local xpNeeded = GetXPForLevel(playerData.level + 1)

    cb({
        name = GetPlayerName(source),
        citizenid = citizenid,
        level = playerData.level,
        xp = playerData.xp,
        xpNeeded = xpNeeded,
        totalCrafted = playerData.total_crafted,
        xpMode = xpMode,
        xpMultiplier = GetXPMultiplier(),
        maxLevel = Config.Levels.MaxLevel,
        rewards = Config.Levels.Rewards,
    })
end)

-- ==========================================
-- GET RECIPES CALLBACK
-- ==========================================

QBCore.Functions.CreateCallback('sh-crafting:server:getRecipes', function(source, cb, benchType)
    local citizenid = GetIdentifier(source)
    if not citizenid then cb({}) return end

    local playerData = GetPlayerData(citizenid)
    local benchConfig = Config.BenchTypes[benchType]
    if not benchConfig then cb({}) return end

    local recipes = {}
    for _, recipe in ipairs(Config.Recipes) do
        for _, cat in ipairs(benchConfig.Categories) do
            if recipe.category == cat then
                local hasIngredients = true
                for _, ing in ipairs(recipe.ingredients) do
                    if not HasItem(source, ing.item, ing.amount) then
                        hasIngredients = false
                        break
                    end
                end

                table.insert(recipes, {
                    id = recipe.id,
                    name = recipe.name,
                    category = recipe.category,
                    categoryLabel = Config.Categories[recipe.category] and Config.Categories[recipe.category].Label or recipe.category,
                    categoryIcon = Config.Categories[recipe.category] and Config.Categories[recipe.category].Icon or '',
                    description = recipe.description,
                    item = recipe.item,
                    amount = recipe.amount,
                    duration = recipe.duration,
                    requiredLevel = recipe.requiredLevel,
                    xp = math.floor(recipe.xp * GetXPMultiplier()),
                    ingredients = recipe.ingredients,
                    model = recipe.model,
                    hasIngredients = hasIngredients,
                    meetsLevel = playerData.level >= recipe.requiredLevel,
                })
                break
            end
        end
    end

    cb(recipes)
end)

-- ==========================================
-- BENCH MANAGEMENT
-- ==========================================

QBCore.Functions.CreateCallback('sh-crafting:server:placeBench', function(source, cb, benchType, coords, heading)
    local citizenid = GetIdentifier(source)
    if not citizenid then cb(false) return end

    -- Check if player has bench item
    if not HasItem(source, Config.BenchItem, 1) then
        Notify(source, 'You do not have a crafting bench!', 'error')
        cb(false)
        return
    end

    -- Check bench limit
    local count = MySQL.scalar.await('SELECT COUNT(*) FROM sh_crafting_benches WHERE owner_citizenid = ? AND is_active = 1', { citizenid })
    if count >= Config.Bench.MaxBenchesPerPlayer then
        Notify(source, 'Max benches reached! (' .. Config.Bench.MaxBenchesPerPlayer .. ')', 'error')
        cb(false)
        return
    end

    -- Remove bench item
    RemoveItem(source, Config.BenchItem, 1)

    -- Generate unique bench ID
    local benchId = 'bench_' .. citizenid .. '_' .. os.time()

    -- Save to database
    MySQL.insert.await([[
        INSERT INTO sh_crafting_benches (bench_id, owner_citizenid, bench_type, coords_x, coords_y, coords_z, heading)
        VALUES (?, ?, ?, ?, ?, ?, ?)
    ]], { benchId, citizenid, benchType, coords.x, coords.y, coords.z, heading })

    Notify(source, 'Crafting bench placed!', 'success')

    cb(benchId)
end)

QBCore.Functions.CreateCallback('sh-crafting:server:pickupBench', function(source, cb, benchId)
    local citizenid = GetIdentifier(source)
    if not citizenid then cb(false) return end

    local bench = MySQL.single.await('SELECT * FROM sh_crafting_benches WHERE bench_id = ? AND is_active = 1', { benchId })
    if not bench then cb(false) return end

    if bench.owner_citizenid ~= citizenid and not IsAdmin(source) then
        Notify(source, 'This is not your bench!', 'error')
        cb(false)
        return
    end

    MySQL.update.await('UPDATE sh_crafting_benches SET is_active = 0 WHERE bench_id = ?', { benchId })
    GiveItem(source, Config.BenchItem, 1)
    Notify(source, 'Bench picked up!', 'success')

    cb(true)
end)

-- Load all active benches on resource start
QBCore.Functions.CreateCallback('sh-crafting:server:getAllBenches', function(source, cb)
    local benches = MySQL.query.await('SELECT * FROM sh_crafting_benches WHERE is_active = 1')
    cb(benches or {})
end)

-- ==========================================
-- USABLE ITEM
-- ==========================================

QBCore.Functions.CreateUseableItem(Config.BenchItem, function(source)
    TriggerClientEvent('sh-crafting:client:useBenchItem', source)
end)

-- ==========================================
-- BENCH SYNC
-- ==========================================

RegisterNetEvent('sh-crafting:server:syncBench', function(benchId, benchType, coords, heading)
    local source = source
    TriggerClientEvent('sh-crafting:client:syncBenchPlaced', -1, benchId, benchType, coords, heading)
end)

RegisterNetEvent('sh-crafting:server:syncRemoveBench', function(benchId)
    local source = source
    TriggerClientEvent('sh-crafting:client:syncBenchRemoved', -1, benchId)
end)

-- ==========================================
-- GLOBAL EXPORTS
-- ==========================================

exports('GetXPMode', GetXPMode)
exports('GetXPMultiplier', GetXPMultiplier)
exports('IsAdmin', IsAdmin)
