Config = {}

-- ==========================================
-- GENERAL SETTINGS
-- ==========================================
Config.Debug = false
Config.BenchItem = 'crafting_bench' -- Item name in qb-inventory

-- ==========================================
-- UI SETTINGS
-- ==========================================
Config.UI = {
    PrimaryColor = '#00BCD4', -- Cyan
    SecondaryColor = '#0097A7',
    AccentColor = '#00E5FF',
    DarkBg = '#0a1929',
    CardBg = '#0d2137',
    TextColor = '#ffffff',
    SuccessColor = '#00E676',
    WarningColor = '#FFD600',
    ErrorColor = '#FF1744',
}

-- ==========================================
-- NPC VENDOR SETTINGS
-- ==========================================
Config.Vendor = {
    Model = 's_m_m_scientist_01',
    Coords = vector4(215.32, -1010.54, 29.29, 160.0),
    Price = 5000,
    Blip = {
        Enable = true,
        Sprite = 566,
        Color = 3,
        Scale = 0.8,
        Label = 'Crafting Vendor',
    },
}

-- ==========================================
-- BENCH SETTINGS
-- ==========================================
Config.Bench = {
    Model = 'prop_tool_bench02',
    PlacementRange = 50.0,
    InteractionDistance = 2.0,
    MaxBenchesPerPlayer = 3,
    PickupEnabled = true,
}

-- ==========================================
-- BENCH TYPES
-- ==========================================
Config.BenchTypes = {
    ['standard'] = {
        Label = 'Standard Workbench',
        Model = 'prop_tool_bench02',
        Description = 'A basic crafting workbench for standard items.',
        Icon = 'fa-solid fa-hammer',
        RequiredLevel = 1,
        Categories = { 'materials', 'tools', 'basic_weapons' },
    },
    ['weapons'] = {
        Label = 'Weapons Workbench',
        Model = 'prop_tool_bench02_ld',
        Description = 'Specialized bench for crafting advanced weapons.',
        Icon = 'fa-solid fa-gun',
        RequiredLevel = 5,
        Categories = { 'weapons', 'ammo', 'attachments' },
    },
    ['electronics'] = {
        Label = 'Electronics Workbench',
        Model = 'prop_toolchest_05',
        Description = 'High-tech bench for electronics and gadgets.',
        Icon = 'fa-solid fa-microchip',
        RequiredLevel = 10,
        Categories = { 'electronics', 'gadgets', 'hacking_tools' },
    },
    ['chemical'] = {
        Label = 'Chemical Lab',
        Model = 'prop_tool_bench02',
        Description = 'Laboratory bench for chemical compounds.',
        Icon = 'fa-solid fa-flask',
        RequiredLevel = 8,
        Categories = { 'chemicals', 'medicine', 'drugs' },
    },
}

-- ==========================================
-- CRAFTING CATEGORIES
-- ==========================================
Config.Categories = {
    ['materials'] = { Label = 'Materials', Icon = 'fa-solid fa-cubes' },
    ['tools'] = { Label = 'Tools', Icon = 'fa-solid fa-wrench' },
    ['basic_weapons'] = { Label = 'Basic Weapons', Icon = 'fa-solid fa-shield' },
    ['weapons'] = { Label = 'Weapons', Icon = 'fa-solid fa-gun' },
    ['ammo'] = { Label = 'Ammunition', Icon = 'fa-solid fa-bullseye' },
    ['attachments'] = { Label = 'Attachments', Icon = 'fa-solid fa-crosshairs' },
    ['electronics'] = { Label = 'Electronics', Icon = 'fa-solid fa-microchip' },
    ['gadgets'] = { Label = 'Gadgets', Icon = 'fa-solid fa-mobile-screen' },
    ['hacking_tools'] = { Label = 'Hacking Tools', Icon = 'fa-solid fa-terminal' },
    ['chemicals'] = { Label = 'Chemicals', Icon = 'fa-solid fa-flask-vial' },
    ['medicine'] = { Label = 'Medicine', Icon = 'fa-solid fa-pills' },
    ['drugs'] = { Label = 'Drugs', Icon = 'fa-solid fa-cannabis' },
}

-- ==========================================
-- CRAFTING RECIPES (BLUEPRINTS)
-- ==========================================
Config.Recipes = {
    -- MATERIALS
    {
        id = 'refined_metal',
        name = 'Refined Metal',
        category = 'materials',
        description = 'A refined piece of metal, useful for crafting.',
        item = 'refined_metal',
        amount = 2,
        duration = 10,
        requiredLevel = 1,
        xp = 15,
        ingredients = {
            { item = 'iron_ore', amount = 3, label = 'Iron Ore' },
            { item = 'coal', amount = 1, label = 'Coal' },
        },
        model = 'prop_cs_metal_bar',
    },
    {
        id = 'steel_plate',
        name = 'Steel Plate',
        category = 'materials',
        description = 'Heavy steel plate for advanced crafting.',
        item = 'steel_plate',
        amount = 1,
        duration = 20,
        requiredLevel = 3,
        xp = 30,
        ingredients = {
            { item = 'refined_metal', amount = 4, label = 'Refined Metal' },
            { item = 'coal', amount = 2, label = 'Coal' },
        },
        model = 'prop_cs_metal_bar',
    },
    -- TOOLS
    {
        id = 'lockpick',
        name = 'Lockpick',
        category = 'tools',
        description = 'A basic lockpick for opening simple locks.',
        item = 'lockpick',
        amount = 1,
        duration = 15,
        requiredLevel = 2,
        xp = 25,
        ingredients = {
            { item = 'refined_metal', amount = 2, label = 'Refined Metal' },
            { item = 'plastic', amount = 1, label = 'Plastic' },
        },
        model = 'prop_cs_keys01',
    },
    {
        id = 'advlockpick',
        name = 'Advanced Lockpick',
        category = 'tools',
        description = 'An advanced lockpick for complex locks.',
        item = 'advancedlockpick',
        amount = 1,
        duration = 30,
        requiredLevel = 5,
        xp = 50,
        ingredients = {
            { item = 'refined_metal', amount = 4, label = 'Refined Metal' },
            { item = 'electronic_parts', amount = 2, label = 'Electronic Parts' },
        },
        model = 'prop_cs_keys01',
    },
    -- BASIC WEAPONS
    {
        id = 'knife',
        name = 'Knife',
        category = 'basic_weapons',
        description = 'A sharp combat knife.',
        item = 'weapon_knife',
        amount = 1,
        duration = 25,
        requiredLevel = 3,
        xp = 40,
        ingredients = {
            { item = 'refined_metal', amount = 3, label = 'Refined Metal' },
            { item = 'rubber', amount = 1, label = 'Rubber' },
        },
        model = 'w_me_knife_01',
    },
    {
        id = 'bat',
        name = 'Baseball Bat',
        category = 'basic_weapons',
        description = 'A sturdy baseball bat.',
        item = 'weapon_bat',
        amount = 1,
        duration = 20,
        requiredLevel = 2,
        xp = 30,
        ingredients = {
            { item = 'wood', amount = 5, label = 'Wood' },
            { item = 'rubber', amount = 1, label = 'Rubber' },
        },
        model = 'w_me_bat',
    },
    -- WEAPONS
    {
        id = 'pistol',
        name = 'Pistol',
        category = 'weapons',
        description = 'A standard 9mm pistol.',
        item = 'weapon_pistol',
        amount = 1,
        duration = 60,
        requiredLevel = 7,
        xp = 100,
        ingredients = {
            { item = 'steel_plate', amount = 3, label = 'Steel Plate' },
            { item = 'rubber', amount = 2, label = 'Rubber' },
            { item = 'weapon_spring', amount = 1, label = 'Weapon Spring' },
        },
        model = 'w_pi_pistol',
    },
    {
        id = 'smg',
        name = 'SMG',
        category = 'weapons',
        description = 'A compact submachine gun.',
        item = 'weapon_smg',
        amount = 1,
        duration = 90,
        requiredLevel = 12,
        xp = 200,
        ingredients = {
            { item = 'steel_plate', amount = 5, label = 'Steel Plate' },
            { item = 'weapon_spring', amount = 2, label = 'Weapon Spring' },
            { item = 'electronic_parts', amount = 2, label = 'Electronic Parts' },
            { item = 'rubber', amount = 3, label = 'Rubber' },
        },
        model = 'w_sb_smg',
    },
    -- AMMO
    {
        id = 'pistol_ammo',
        name = 'Pistol Ammo',
        category = 'ammo',
        description = 'Box of 9mm ammunition.',
        item = 'pistol_ammo',
        amount = 24,
        duration = 15,
        requiredLevel = 5,
        xp = 20,
        ingredients = {
            { item = 'refined_metal', amount = 2, label = 'Refined Metal' },
            { item = 'gunpowder', amount = 1, label = 'Gunpowder' },
        },
        model = 'prop_box_ammo01a',
    },
    -- ELECTRONICS
    {
        id = 'radio',
        name = 'Radio',
        category = 'electronics',
        description = 'A portable radio device.',
        item = 'radio',
        amount = 1,
        duration = 25,
        requiredLevel = 4,
        xp = 35,
        ingredients = {
            { item = 'electronic_parts', amount = 3, label = 'Electronic Parts' },
            { item = 'plastic', amount = 2, label = 'Plastic' },
        },
        model = 'prop_cs_hand_radio',
    },
    -- MEDICINE
    {
        id = 'bandage',
        name = 'Bandage',
        category = 'medicine',
        description = 'A medical bandage for treating wounds.',
        item = 'bandage',
        amount = 3,
        duration = 10,
        requiredLevel = 1,
        xp = 10,
        ingredients = {
            { item = 'cloth', amount = 2, label = 'Cloth' },
        },
        model = 'prop_cs_bandage',
    },
    {
        id = 'firstaid',
        name = 'First Aid Kit',
        category = 'medicine',
        description = 'A complete first aid kit.',
        item = 'firstaid',
        amount = 1,
        duration = 30,
        requiredLevel = 6,
        xp = 60,
        ingredients = {
            { item = 'bandage', amount = 3, label = 'Bandage' },
            { item = 'painkillers', amount = 2, label = 'Painkillers' },
            { item = 'plastic', amount = 1, label = 'Plastic' },
        },
        model = 'prop_ld_health_pack',
    },
}

-- ==========================================
-- LEVEL SYSTEM
-- ==========================================
Config.Levels = {
    MaxLevel = 50,
    BaseXP = 100,
    Multiplier = 1.35,
    Rewards = {
        [2] = { type = 'item', item = 'refined_metal', amount = 10, label = 'Refined Metal x10' },
        [5] = { type = 'item', item = 'steel_plate', amount = 5, label = 'Steel Plate x5' },
        [10] = { type = 'money', amount = 10000, label = '$10,000 Bonus' },
        [15] = { type = 'item', item = 'weapon_spring', amount = 5, label = 'Weapon Spring x5' },
        [20] = { type = 'money', amount = 25000, label = '$25,000 Bonus' },
        [25] = { type = 'item', item = 'electronic_parts', amount = 10, label = 'Electronic Parts x10' },
        [30] = { type = 'money', amount = 50000, label = '$50,000 Bonus' },
        [40] = { type = 'money', amount = 100000, label = '$100,000 Bonus' },
        [50] = { type = 'money', amount = 250000, label = '$250,000 Grand Master Bonus' },
    },
}

-- ==========================================
-- ADMIN SETTINGS
-- ==========================================
Config.Admin = {
    Command = 'craftadmin',
    AllowedGroups = { 'admin', 'god', 'superadmin' },
}

-- ==========================================
-- QUEUE SETTINGS
-- ==========================================
Config.Queue = {
    MaxQueueSize = 5,
    AllowMultipleSame = true,
}

-- ==========================================
-- XP MULTIPLIER MODES (Admin toggle)
-- ==========================================
Config.XPModes = {
    ['normal'] = { multiplier = 1.0, label = 'Normal (1x)' },
    ['double'] = { multiplier = 2.0, label = 'Double (2x)' },
    ['triple'] = { multiplier = 3.0, label = 'Triple (3x)' },
}

-- ==========================================
-- NOTIFICATION DURATION
-- ==========================================
Config.NotifyDuration = 5000
