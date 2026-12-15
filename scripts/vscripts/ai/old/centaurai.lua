--[[
Unit AI
]]
require( "AI/ai_core_demon" )
require( "AI/basic_spell_casting_ai" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.25 )
	behaviorSystem = AICore_Demon:CreateBehaviorSystem( { BehaviorAttackAncient } )--, BehaviorRun }-- } )

	thisEntity.mail = thisEntity:FindItemInInventory( "item_blade_mail" )
	thisEntity.mailAcquireRange = 300

	thisEntity.stomp = thisEntity:FindAbilityByName( "centaur_hoof_stomp" )
	thisEntity.stompAcquireRange = 280

	thisEntity.edge = thisEntity:FindAbilityByName( "centaur_double_edge" )
	thisEntity.edgeAcquireRange = 370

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

	local hEnemies = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.mailAcquireRange )
	local hTarget = GetRandomUnique( hEnemies )

	local hEnemies_2 = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.stompAcquireRange )
	local hTarget_2 = GetRandomUnique( hEnemies_2 )

	local hEnemies_3 = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.edgeAcquireRange )
	local hTarget_3 = GetRandomUnique( hEnemies_3 )

	if hTarget and thisEntity.mail:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.mail:entindex(),
		}
	elseif hTarget_2 and thisEntity.stomp:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget_2) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.stomp:entindex(),
		}
	elseif hTarget_3 and thisEntity.edge:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget_3) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = thisEntity.edge:entindex(),
			TargetIndex = hTarget_3:entindex(),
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
