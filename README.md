# SH-Crafting | Advanced 3D Crafting System for FiveM

A professional, feature-rich crafting system for FiveM servers running **QBCore Framework**. Inspired by NextGen Crafting, this resource provides a sleek 3D crafting interface with leveling, blueprints, queue system, portable benches, and a full admin panel.

![Version](https://img.shields.io/badge/version-1.0.0-cyan)
![Framework](https://img.shields.io/badge/framework-QBCore-blue)
![FiveM](https://img.shields.io/badge/platform-FiveM-orange)

---

## Features

### Crafting System
- **3D Crafting Interface** — Modern, animated UI with rotating 3D model previews
- **Blueprints / Recipes** — Fully configurable recipes with ingredients, duration, and XP rewards
- **Category System** — Organized categories: Materials, Tools, Weapons, Electronics, Medicine, and more
- **Crafting Queue** — Queue up to 5 items with real-time progress tracking
- **Circular Progress Ring** — Visual crafting progress overlay

### Portable Crafting Benches
- **NPC Vendor** — Buy crafting benches from an NPC with blip on map
- **Inventory Item** — Bench goes to your QBCore inventory
- **Placement System** — Place benches anywhere with raycast placement, rotation via scroll
- **Multiple Bench Types** — Standard, Weapons, Electronics, Chemical (each with different categories)
- **Pick Up & Reposition** — Pick up benches and move them anytime
- **Synced Across Players** — All players see placed benches

### Level & XP System
- **Per-Player Levels** — Each player has their own crafting level (1-50)
- **XP Progress Bar** — Visual XP bar with percentage display
- **Level Rewards** — Configurable rewards at specific levels (items, money)
- **XP Multiplier Modes** — Admin can set Normal (1x), Double (2x), or Triple (3x) XP
- **Level Up Animation** — Flashy level-up overlay with sound effect

### Player Profile
- **Personal Info Page** — View your name, citizen ID, level, XP, items crafted
- **Stats Dashboard** — Level, Current XP, Items Crafted, XP Multiplier
- **Large Progress Bar** — See exactly how close you are to the next level

### Admin Panel (`/craftadmin`)
- **Overview Dashboard** — Total players, active benches, total crafted, average level
- **Player Management** — View all players, edit levels, reset player data
- **Bench Management** — View all benches with locations, teleport to bench, delete bench
- **XP Mode Control** — Toggle between Normal/Double/Triple XP modes
- **Crafting Toggle** — Enable/disable crafting server-wide
- **Crafting History** — View recent 50 craft logs with player, recipe, XP earned

### Design
- **Cyan Primary Theme** — Sleek dark UI with cyan/teal accents
- **Glass Morphism** — Modern glass-panel design with blur effects
- **Orbitron & Rajdhani Fonts** — Futuristic typography
- **Smooth Animations** — Fade-ins, glow effects, rotating 3D previews
- **Responsive Layout** — Clean 3-column crafting layout

---

## Dependencies

- [qb-core](https://github.com/qbcore-framework/qb-core)
- [qb-target](https://github.com/qbcore-framework/qb-target)
- [qb-inventory](https://github.com/qbcore-framework/qb-inventory)
- [oxmysql](https://github.com/overextended/oxmysql)

---

## Installation

1. **Download** and place `sh-crafting` in your `resources` folder

2. **Import SQL** — Run `sql/install.sql` in your database

3. **Add Item** to `qb-core/shared/items.lua`:
```lua
crafting_bench = { name = 'crafting_bench', label = 'Crafting Bench', weight = 5000, type = 'item', image = 'crafting_bench.png', unique = false, useable = true, shouldClose = true, description = 'A portable crafting bench' },
```

4. **Start Resource** — Add to your `server.cfg`:
```
ensure sh-crafting
```

5. **Admin Access** — Give admin permission:
```
add_ace group.admin sh-crafting.admin allow
```

---

## Configuration

All settings are in `config.lua`:

| Setting | Description |
|---------|-------------|
| `Config.BenchItem` | Inventory item name for benches |
| `Config.Vendor.Coords` | NPC vendor location |
| `Config.Vendor.Price` | Bench purchase price |
| `Config.Bench.MaxBenchesPerPlayer` | Max benches per player |
| `Config.Levels.MaxLevel` | Maximum crafting level |
| `Config.Levels.BaseXP` | Base XP needed for level 2 |
| `Config.Levels.Multiplier` | XP scaling per level |
| `Config.Admin.Command` | Admin panel command |
| `Config.Admin.AllowedGroups` | QBCore groups with admin access |

### Adding Recipes
```lua
{
    id = 'my_item',
    name = 'My Custom Item',
    category = 'tools',
    description = 'A custom crafted item.',
    item = 'my_item_name',
    amount = 1,
    duration = 30,
    requiredLevel = 5,
    xp = 50,
    ingredients = {
        { item = 'iron_ore', amount = 3, label = 'Iron Ore' },
    },
    model = 'prop_tool_01',
},
```

### Adding Bench Types
```lua
['my_bench'] = {
    Label = 'My Custom Bench',
    Model = 'prop_workbench_01',
    Description = 'A specialized crafting bench.',
    Icon = 'fa-solid fa-screwdriver-wrench',
    RequiredLevel = 1,
    Categories = { 'tools', 'materials' },
},
```

---

## Commands

| Command | Description | Permission |
|---------|-------------|------------|
| `/craftadmin` | Open admin panel | Admin only |

---

## File Structure

```
sh-crafting/
├── fxmanifest.lua          # Resource manifest
├── config.lua              # All configuration
├── client/
│   ├── main.lua            # Vendor, events, cleanup
│   ├── bench.lua           # Bench placement & interaction
│   ├── nui.lua             # NUI callbacks
│   └── admin.lua           # Admin panel opener
├── server/
│   ├── main.lua            # Framework, helpers, vendor, callbacks
│   ├── crafting.lua         # Crafting logic, XP, leveling
│   └── admin.lua           # Admin panel data & actions
├── html/
│   ├── index.html          # NUI HTML
│   ├── css/style.css       # Cyan theme styles
│   └── js/
│       ├── app.js          # Main app logic
│       ├── crafting.js     # Crafting & queue logic
│       └── admin.js        # Admin panel logic
└── sql/
    └── install.sql         # Database schema
```

---

## License

This resource is provided as-is for use on your FiveM server.
