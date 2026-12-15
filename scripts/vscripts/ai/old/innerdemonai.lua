--[[
Map Boss AI
]]
require( "AI/ai_core_demon" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.25 )
	behaviorSystem = AICore_Demon:CreateBehaviorSystem( { BehaviorAttackAncient } )--, BehaviorRun }-- } )

	thisEntity.pitPosition = Vector(4184.937500, -1892.781250, 159.998047)

	thisEntity.disruption = thisEntity:FindAbilityByName( "boss_inner_demon_disruption" )
	thisEntity.disruptionAcquireRange = 800

	thisEntity.purge = thisEntity:FindAbilityByName( "boss_inner_demon_demonic_purge" )
	thisEntity.purgeAcquireRange = 800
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
	self.endTime = GameRules:GetGameTime() + 1
	local hEnemies = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.disruptionAcquireRange )
	local hTarget = GetRandomUnique( hEnemies )
	if hTarget and thisEntity.disruption:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) then
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			UnitIndex = thisEntity:entindex(),
			TargetIndex = hTarget:entindex(),
			AbilityIndex = thisEntity.disruption:entindex()
		}

	elseif hTarget and thisEntity.purge:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) then
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			UnitIndex = thisEntity:entindex(),
			TargetIndex = hTarget:entindex(),
			AbilityIndex = thisEntity.purge:entindex()
		}

	else 
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
			UnitIndex = thisEntity:entindex(),
			Position = thisEntity.pitPosition
		}
	end	
end

BehaviorAttackAncient.Continue = BehaviorAttackAncient.Begin

function BehaviorAttackAncient:Think(dt)
end