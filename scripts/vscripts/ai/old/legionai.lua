require( "ai_core" )
require( "AI/basic_spell_casting_ai" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )

	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate_lc_arcana", {} )
	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate_lc_dualwield", {} )


	thisEntity:SetContextThink( "AIThink", AIThink, 0.25 )
	behaviorSystem = AICore:CreateBehaviorSystem( { BehaviorAttackAncient } )--, BehaviorRun }-- } )

	thisEntity.pitPosition = Vector(4184.937500, -1892.781250, 159.998047)

	thisEntity.pta = thisEntity:FindAbilityByName( "jungle_commander_pta" )

	thisEntity.duel = thisEntity:FindAbilityByName( "jungle_commander_duel" )
	thisEntity.duelAcquireRange = 500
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
	self.endTime = GameRules:GetGameTime() + 5


	local hEnemies = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.duelAcquireRange )
	local hTarget = GetRandomUnique( hEnemies )

	if hTarget and thisEntity.pta:IsFullyCastable() and thisEntity:GetHealth() < ( thisEntity:GetMaxHealth() * 0.75 ) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = thisEntity.pta:entindex(),
			TargetIndex = thisEntity:entindex(),
		}
	elseif hTarget and thisEntity.duel:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) and thisEntity:GetHealth() < ( thisEntity:GetMaxHealth() * 0.5 ) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = thisEntity.duel:entindex(),
			TargetIndex = hTarget:entindex(),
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