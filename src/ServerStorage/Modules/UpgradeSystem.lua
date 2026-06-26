--[[
	UpgradeSystem.lua
	Manages player upgrades and their effects.
	Upgrades: SpawnSpeed (faster spawning), MaxCapacity (more poops)
]]

local Config = require(script.Parent:WaitForChild("Config"))

local UpgradeSystem = {}
UpgradeSystem.__index = UpgradeSystem

--- Calculate cost for specific upgrade level
function UpgradeSystem.GetUpgradeCost(upgradeName, level)
	local upgradeConfig = Config.Upgrades[upgradeName]
	if not upgradeConfig then
		return nil
	end
	
	-- Cost increases exponentially: baseCost * (multiplier ^ level)
	local cost = upgradeConfig.baseCost * (upgradeConfig.costMultiplier ^ level)
	return math.floor(cost)
end

--- Get upgrade effect value
function UpgradeSystem.GetUpgradeEffect(upgradeName, level)
	local upgradeConfig = Config.Upgrades[upgradeName]
	if not upgradeConfig then
		return nil
	end
	
	return upgradeConfig.effect * level
end

--- Calculate spawn interval based on SpawnSpeed upgrade level
function UpgradeSystem.GetSpawnInterval(upgradeLevel)
	local baseInterval = Config.Spawn.initialInterval
	local reduction = UpgradeSystem.GetUpgradeEffect("SpawnSpeed", upgradeLevel)
	local finalInterval = math.max(Config.Spawn.minInterval, baseInterval - reduction)
	return finalInterval
end

--- Calculate max capacity based on MaxCapacity upgrade level
function UpgradeSystem.GetMaxCapacity(upgradeLevel)
	local baseCapacity = Config.Spawn.maxCapacity
	local bonus = UpgradeSystem.GetUpgradeEffect("MaxCapacity", upgradeLevel)
	local finalCapacity = math.min(Config.Spawn.maxCapacityUpgrade, baseCapacity + bonus)
	return finalCapacity
end

--- Get maximum upgrade level for an upgrade type
function UpgradeSystem.GetMaxLevel(upgradeName)
	local upgradeConfig = Config.Upgrades[upgradeName]
	if upgradeConfig then
		return upgradeConfig.levels
	end
	return 0
end

--- Validate if player can afford an upgrade
function UpgradeSystem.CanAffordUpgrade(currentMoney, upgradeName, currentLevel)
	if currentLevel >= UpgradeSystem.GetMaxLevel(upgradeName) then
		return false, "Max level reached"
	end
	
	local cost = UpgradeSystem.GetUpgradeCost(upgradeName, currentLevel)
	if currentMoney >= cost then
		return true, cost
	end
	
	return false, "Insufficient funds"
end

--- Apply upgrade to player data
function UpgradeSystem.ApplyUpgrade(playerData, upgradeName)
	if not playerData.upgrades[upgradeName] then
		return false, "Invalid upgrade"
	end
	
	local currentLevel = playerData.upgrades[upgradeName]
	local maxLevel = UpgradeSystem.GetMaxLevel(upgradeName)
	
	if currentLevel >= maxLevel then
		return false, "Max level reached"
	end
	
	-- Check cost
	local cost = UpgradeSystem.GetUpgradeCost(upgradeName, currentLevel)
	
	-- Subtract money
	if playerData.money >= cost then
		playerData.money = playerData.money - cost
		playerData.upgrades[upgradeName] = currentLevel + 1
		return true, "Upgrade purchased", playerData.upgrades[upgradeName]
	end
	
	return false, "Insufficient funds"
end

--- Get all upgrade info for a player
function UpgradeSystem.GetPlayerUpgradeInfo(playerData)
	local info = {}
	
	for upgradeName, _ in pairs(playerData.upgrades) do
		local currentLevel = playerData.upgrades[upgradeName]
		local maxLevel = UpgradeSystem.GetMaxLevel(upgradeName)
		local nextCost = currentLevel < maxLevel and UpgradeSystem.GetUpgradeCost(upgradeName, currentLevel) or nil
		
		info[upgradeName] = {
			currentLevel = currentLevel,
			maxLevel = maxLevel,
			nextCost = nextCost,
			nextEffect = currentLevel < maxLevel and UpgradeSystem.GetUpgradeEffect(upgradeName, currentLevel + 1) or nil,
		}
	end
	
	return info
end

return UpgradeSystem
