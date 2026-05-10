-- ==========================================
-- SH-CRAFTING DATABASE SCHEMA
-- ==========================================

CREATE TABLE IF NOT EXISTS `sh_crafting_players` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL UNIQUE,
    `level` INT DEFAULT 1,
    `xp` INT DEFAULT 0,
    `total_crafted` INT DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `sh_crafting_benches` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `bench_id` VARCHAR(50) NOT NULL UNIQUE,
    `owner_citizenid` VARCHAR(50) NOT NULL,
    `bench_type` VARCHAR(50) NOT NULL DEFAULT 'standard',
    `coords_x` FLOAT NOT NULL,
    `coords_y` FLOAT NOT NULL,
    `coords_z` FLOAT NOT NULL,
    `heading` FLOAT NOT NULL DEFAULT 0.0,
    `is_active` TINYINT(1) DEFAULT 1,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_owner` (`owner_citizenid`),
    INDEX `idx_bench_id` (`bench_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `sh_crafting_history` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `recipe_id` VARCHAR(100) NOT NULL,
    `bench_id` VARCHAR(50),
    `xp_earned` INT DEFAULT 0,
    `crafted_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_citizenid` (`citizenid`),
    INDEX `idx_recipe` (`recipe_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `sh_crafting_settings` (
    `key` VARCHAR(50) PRIMARY KEY,
    `value` VARCHAR(255) NOT NULL,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO `sh_crafting_settings` (`key`, `value`) VALUES
    ('xp_mode', 'normal'),
    ('crafting_enabled', 'true');
