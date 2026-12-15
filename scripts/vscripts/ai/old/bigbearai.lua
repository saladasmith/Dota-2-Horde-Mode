--[[
Unit AI
]]
require( "AI/ai_core_norepeat_fast" )
require( "AI/basic_spell_casting_ai" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.25 )
	behaviorSystem = AICore_NoRepeat_Fast:CreateBehaviorSystem( { BehaviorAttackAncient } )--, BehaviorRun }-- } )

	thisEntity.blink = thisEntity:FindItemInInventory( "item_blink_2" )
	thisEntity.blinkAcquireRange = 1300

	thisEntity.clap = thisEntity:FindAbilityByName( "polar_furbolg_ursa_warrior_thunder_clap" )
	thisEntity.clapAcquireRange = 360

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

	local hEnemies = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.blinkAcquireRange )
	local hTarget = GetRandomUnique( hEnemies )

	local hEnemies_2 = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.clapAcquireRange )
	local hTarget_2 = GetRandomUnique( hEnemies_2 )
	

	if self.aggro == true and self.target:IsAlive() then
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
			UnitIndex = thisEntity:entindex(),
			TargetIndex = self.target:entindex()
		}
	elseif hTarget and thisEntity.blink:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
			Position = hTarget:GetOrigin(),
			AbilityIndex = thisEntity.blink:entindex()
		}
		self.aggro = true
		self.target = hTarget
		Timers:CreateTimer(6, function()
			self.aggro = false
		end)
	elseif hTarget_2 and thisEntity.clap:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget_2) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.clap:entindex()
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
