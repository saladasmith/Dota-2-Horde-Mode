--[[
Map Boss AI
]]
require( "AI/ai_core_demon" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.25 )
	behaviorSystem = AICore_Demon:CreateBehaviorSystem( { BehaviorAttackAncient } )--, BehaviorRun }-- } )

	thisEntity.ray = thisEntity:FindAbilityByName( "lifeform_gamma_ray" )
	thisEntity.rayAcquireRange = 1500

	thisEntity.control = thisEntity:FindAbilityByName( "lifeform_mind_control" )
	thisEntity.controlAcquireRange = 1300

	thisEntity.summon = thisEntity:FindAbilityByName( "lifeform_summon_sentinel" )
	thisEntity.summonAcquireRange = 1500

	thisEntity.torrent = thisEntity:FindAbilityByName( "lifeform_torrents" )

	thisEntity.portal = thisEntity:FindAbilityByName( "lifeform_portal" )
end

function AIThink()
	if thisEntity:IsNull() or not thisEntity:IsAlive() then
		return nil -- deactivate this think function
	end



	return behaviorSystem:Think()
end

BehaviorAttackAncient = {}

function BehaviorAttackAncient:Evaluate()
	local desire = 0	
	local nonAAFriendCount = 0
	local allFriends = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _,friend in pairs(allFriends) do
		if not friend:IsNull() and friend:IsAlive() and friend:GetUnitName() ~= "npc_dota_creature_ancient_apparition" then
			nonAAFriendCount = nonAAFriendCount + 1
		end
	end
	if nonAAFriendCount < 3 then
		desire = 3
	end

	return desire
end




function BehaviorAttackAncient:Begin()
	if GameRules:IsGamePaused() == true then
		return
	end
	self.endTime = GameRules:GetGameTime() + 2
	local hAncient = Entities:FindByName( nil, "dota_goodguys_fort" )

	local hEnemies = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.rayAcquireRange )
	local hTarget = GetRandomUnique( hEnemies )

	local hEnemies_2 = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.rayAcquireRange )
	local hTarget_2 = GetRandomUnique( hEnemies_2 )

	if thisEntity:IsChanneling() == true then return end

	if hTarget and hTarget:IsAlive() and thisEntity.ray:IsFullyCastable() and thisEntity.ray:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) and not thisEntity:IsChanneling() == true then
		self.endTime = GameRules:GetGameTime() + 11
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.ray:entindex(),
		}	
	elseif hTarget_2 and hTarget_2:IsAlive() and thisEntity.control:IsFullyCastable() and thisEntity.control:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget_2) and not thisEntity:IsChanneling() == true then
		self.endTime = GameRules:GetGameTime() + 11
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			UnitIndex = thisEntity:entindex(),
			TargetIndex = hTarget_2:entindex(),
			AbilityIndex = thisEntity.control:entindex()
		}
	elseif hTarget and hTarget:IsAlive() and thisEntity.summon:IsFullyCastable() and thisEntity.summon:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) and not thisEntity:IsChanneling() == true then
		self.endTime = GameRules:GetGameTime() + 11
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.summon:entindex(),
		}
	elseif hTarget and hTarget:IsAlive() and thisEntity.torrent:IsFullyCastable() and thisEntity.torrent:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) and not thisEntity:IsChanneling() == true then
		self.endTime = GameRules:GetGameTime() + 15
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.torrent:entindex(),
		}	
	elseif hAncient ~= nil and not hAncient:IsInvulnerable() and not thisEntity:IsChanneling() then
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
			UnitIndex = thisEntity:entindex(),
			Position = hAncient:GetOrigin()+Vector(350,350,0)
		}
	elseif hAncient ~= nil then
		local towers = FindUnitsInRadius(DOTA_TEAM_BADGUYS, hAncient:GetOrigin(), nil, 10000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
		for _, tower in pairs(towers) do
			if tower:IsTower() and not tower:IsInvulnerable() then
				self.order =
				{
					OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
					UnitIndex = thisEntity:entindex(),
					Position = tower:GetOrigin()
				}
				break
			end
		end
	end
end

BehaviorAttackAncient.Continue = BehaviorAttackAncient.Begin

function BehaviorAttackAncient:Think(dt)
end