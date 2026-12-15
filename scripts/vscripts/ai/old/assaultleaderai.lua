--[[
Unit AI
]]
require( "AI/ai_core" )
require( "AI/basic_spell_casting_ai" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )



	thisEntity:SetContextThink( "AIThink", AIThink, 0.25 )
	behaviorSystem = AICore:CreateBehaviorSystem( { BehaviorAttackAncient } )--, BehaviorRun }-- } )

	thisEntity.hypno = thisEntity:FindAbilityByName( "assault_commander_hypnosis" )
	thisEntity.hypnoAcquireRange = 1000

	thisEntity.pipe = thisEntity:FindItemInInventory("item_pipe")
	thisEntity.pipeAcquireRange = 1000

	thisEntity.gg = thisEntity:FindItemInInventory("item_guardian_greaves")
	thisEntity.ggAcquireRange = 1000

end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsOwnedByAnyPlayer() then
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
	local hAncient = Entities:FindByName( nil, "dota_goodguys_fort" )
	---------------------------------------------------------------------------------------
	local hEnemies = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.hypnoAcquireRange )
	local hTarget = GetRandomUnique( hEnemies )
	---------------------------------------------------------------------------------------


	if hTarget and thisEntity.hypno:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) and not thisEntity:IsChanneling() then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = thisEntity.hypno:entindex(),
			TargetIndex = hTarget:entindex(),
		}
	elseif hTarget and thisEntity.pipe:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) and not thisEntity:IsChanneling() then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.pipe:entindex()
		}
	elseif hTarget and thisEntity.gg:IsFullyCastable() and thisEntity:GetHealth() < (thisEntity:GetMaxHealth() * 0.8)  and not thisEntity:IsChanneling() then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.gg:entindex()
		}
	elseif hAncient ~= nil and not hAncient:IsInvulnerable() then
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



