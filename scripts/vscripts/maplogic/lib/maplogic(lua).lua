--
-- Created by IntelliJ IDEA.
-- User: Diellan
-- Date: 3/12/2016
-- Time: 3:55 PM
-- To change this template use File | Settings | File Templates.
--
local mapInfo = LoadKeyValues('scripts/vscripts/maplogic/settings.kv')
local MAP_LOGIC_DIFFICULTY_EASY = 0
local MAP_LOGIC_DIFFICULTY_MEDIUM = 1
local MAP_LOGIC_DIFFICULTY_HARD = 2
local MAP_LOGIC_DIFFICULTY_ULTRA = 3

-- Constants used for pretty formatting, as well as strings
local printPrefix = 'Map Logic: '
local errorInitCalledTwice = 'Please ensure you only make a single call to mapLogic:init, only the first call actually works.'

local messageStarting = 'Map Logic module is trying to init...'

-- Create the map logic class
if mapLogic == nil then
	_G.mapLogic = class({})
end

-- Function that will setup stat collection
function mapLogic:Init(keys)
	-- Only allow init to be run once
	if self.DONE_INIT then
		DebugPrint(printPrefix .. errorInitCalledTwice)
		return
	end

	self.DONE_INIT = true
	self.DIFFICULTY = MAP_LOGIC_DIFFICULTY_MEDIUM
	self.PLAYERS = 2

	-- Print the intro message
	DebugPrint(printPrefix .. messageStarting)

	self.MAP = GetMapName()

	ShowMessage('Map name when called upon in the test client:' .. self.MAP)
	local mapData = mapInfo[string.lower(self.MAP)]
	if mapData == nil then
		mapData = mapInfo.Default
	end

	self:SetDifficultyValues(keys)
	self:SetFriendlyBuildings(mapData)

	Timers:CreateTimer(0.8, function() self:SetEnemyBuildings(mapData) 	end)
	
	self:SetBarracksGlobal()

	self:SetSpawns(mapData)
end

-- Function that will set various settings based on difficulty
function mapLogic:SetDifficultyValues(keys)
	local playerCount = PlayerResource:GetPlayerCountForTeam(DOTA_TEAM_GOODGUYS)
	local heroCount = HeroList:GetHeroCount()

	self.PLAYERS = playerCount
	_G.PLAYER_COUNT = self.PLAYERS
	if keys.DIFFICULTY ~= nil then
		self.DIFFICULTY = keys.DIFFICULTY
	end
end

-- Function that will grant the abilities to the friendly towers
function mapLogic:SetFriendlyBuildings(mapInfo)
	local hRadientAncient = Entities:FindByName(nil, "dota_goodguys_fort")

	local hGDefAbility = hRadientAncient:AddAbility("ancient_global_defense")
	hGDefAbility:SetLevel(0)

	local hGOffAbility = hRadientAncient:AddAbility("ancient_global_offense")
	hGOffAbility:SetLevel(0)

	local hDiffAbility = hRadientAncient:AddAbility("ancient_global_difficulty")
	hDiffAbility:SetLevel(self.DIFFICULTY)

	-- Find all friendly buildings on the map
	local buildings = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Vector(0,0,0), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)

	-- Iterate through each one
	for _, building in pairs(buildings) do

		-- Parameters
		local building_name = building:GetName()
		DebugPrint(building_name)

		-- Identify the building type
		if building:IsTower() then

			building:AddAbility("tower_effect_aura")
			local tower_effect_aura = building:FindAbilityByName("tower_effect_aura")
			tower_effect_aura:SetLevel(0)

			building:AddAbility("tower_enhancer")
			local tower_enhancer = building:FindAbilityByName("tower_enhancer")
			tower_enhancer:SetLevel(0)

			building:AddAbility("tower_radiant_multi_shot")
			local tower_radiant_multi_shot = building:FindAbilityByName("tower_radiant_multi_shot")
			tower_radiant_multi_shot:SetLevel(0)
      
			building:AddAbility("tower_offense_penalty")
			local ancient_ability = building:FindAbilityByName("tower_offense_penalty")
			ancient_ability:SetLevel(1)

			if (mapInfo.topLaneSpawner == nil and string.find(building_name, "top_1")) then
				tower_effect_aura:SetLevel(4)
				tower_enhancer:SetLevel(10)
				tower_radiant_multi_shot:SetLevel(4)
			end

			if (mapInfo.botLaneSpawner == nil and string.find(building_name, "bot_1")) then
				tower_effect_aura:SetLevel(4)
				tower_enhancer:SetLevel(10)
				tower_radiant_multi_shot:SetLevel(4)
			end

		elseif string.find(building_name, "rax_melee") then
			building:AddAbility("barracks_defense_penalty")
			local barracks_defense_penalty = building:FindAbilityByName("barracks_defense_penalty")
			barracks_defense_penalty:SetLevel(1)
			building:AddAbility("barracks_creep_number")
			local barracks_creep_number = building:FindAbilityByName("barracks_creep_number")
			barracks_creep_number:SetLevel(0)

		elseif string.find(building_name, "rax_range") then
			building:AddAbility("barracks_defense_penalty")
			local barracks_defense_penalty = building:FindAbilityByName("barracks_defense_penalty") 
			barracks_defense_penalty:SetLevel(1)
			building:AddAbility("barracks_creep_attributes")
			local barracks_creep_attributes = building:FindAbilityByName("barracks_creep_attributes")
			barracks_creep_attributes:SetLevel(0)
		end
	end
end

-- Function that will grant the abilities to the enemy towers
function mapLogic:SetEnemyBuildings(mapInfo)
	local hRadientAncient = Entities:FindByName(nil, "dota_goodguys_fort")
	local hDiffAbility = hRadientAncient:FindAbilityByName("ancient_global_difficulty")

	-- Find all enemy buildings on the map
	local buildings = FindUnitsInRadius(DOTA_TEAM_GOODGUYS, Vector(0,0,0), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)

	-- Iterate through each one
	for _, building in pairs(buildings) do
		building:AddNewModifier(building, nil, "modifier_give_vision", {duration = 1})
		-- Parameters
		local building_name = building:GetName()
		DebugPrint(building_name)

		-- Identify the building type
		if building:IsTower() then
			building:AddNewModifier(hRadientAncient, hDiffAbility, "modifier_ancient_global_difficulty_tower_buff", {})

			building:AddNewModifier(building, nil, "modifier_give_vision", {duration = 1})
			DebugPrint("Adding abilities to enemy tower")

			-- Add abilities
			building:AddAbility("tower_offense_penalty")
			local ancient_ability = building:FindAbilityByName("tower_offense_penalty")
			ancient_ability:SetLevel(1)

			building:AddAbility("tower_enhancer")
			local tower_enhancer = building:FindAbilityByName("tower_enhancer")

			building:AddAbility("tower_effect_aura")
			local tower_effect_aura = building:FindAbilityByName("tower_effect_aura")

			building:AddAbility("tower_radiant_multi_shot")
			local tower_dire_multi_shot = building:FindAbilityByName("tower_radiant_multi_shot")
      
      		building:AddAbility("tower_anti_sniper")
			local tower_antisniper = building:FindAbilityByName("tower_anti_sniper")
			tower_antisniper:SetLevel(1)

			if string.find(building_name, "1") then
				tower_enhancer:SetLevel(1)
				tower_effect_aura:SetLevel(1)
				tower_dire_multi_shot:SetLevel(1)
			elseif string.find(building_name, "2") then
				tower_enhancer:SetLevel(4)
				tower_effect_aura:SetLevel(2)
				tower_dire_multi_shot:SetLevel(2)
			elseif string.find(building_name, "3") then
				tower_enhancer:SetLevel(7)
				tower_effect_aura:SetLevel(3)
				tower_dire_multi_shot:SetLevel(3)
			elseif string.find(building_name, "4") then
				tower_enhancer:SetLevel(10)
				tower_effect_aura:SetLevel(4)
				tower_dire_multi_shot:SetLevel(4)
			end

		elseif string.find(building_name, "rax_melee") then
			building:AddNewModifier(building, nil, "modifier_give_vision", {duration = 1})
			DebugPrint("Adding abilities to enemy melee rax")
			-- Add passive buff
			building:AddAbility("barracks_defense_penalty")
			local ancient_ability = building:FindAbilityByName("barracks_defense_penalty")
			ancient_ability:SetLevel(1)

		elseif string.find(building_name, "rax_range") then
			building:AddNewModifier(building, nil, "modifier_give_vision", {duration = 1})
			DebugPrint("Adding abilities to enemy ranged rax")
			-- Add passive buff
			building:AddAbility("barracks_defense_penalty")
			local barracks_defense_penalty = building:FindAbilityByName("barracks_defense_penalty")
			barracks_defense_penalty:SetLevel(1)

		elseif building:IsFort() then
			building:AddNewModifier(building, nil, "modifier_give_vision", {duration = -1})
			
			building:AddAbility("ancient_global_defense")
			local ancient_global_defense = building:FindAbilityByName("ancient_global_defense")
			ancient_global_defense:SetLevel(0)

			
			building:AddAbility("ancient_global_offense")
			local ancient_global_offense = building:FindAbilityByName("ancient_global_offense")
			ancient_global_offense:SetLevel(0)

		end

	end
end

function mapLogic:SetBarracksGlobal()
  _G.GameMode.BarracksMidMeleeLvl = 0
  _G.GameMode.BarracksMidRangedLvl = 0
  _G.GameMode.BarracksTopMeleeLvl = 0
  _G.GameMode.BarracksTopRangedLvl = 0
  _G.GameMode.BarracksBotMeleeLvl = 0
  _G.GameMode.BarracksBotRangedLvl = 0
end

require('Spawners')

-- function that sets the timers for all the wave spawns
function mapLogic:SetSpawns(mapInfo)
	Spawners:StartSpawners(self.DIFFICULTY, self.PLAYERS, mapInfo)
end
