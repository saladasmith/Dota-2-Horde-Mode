--[[
Unit AI
]]

require( "AI/ai_core_demon" )
require( "AI/basic_spell_casting_ai" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.25 )
	behaviorSystem = AICore_Demon:CreateBehaviorSystem( { BehaviorAttackAncient } )

	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate", {} )

	local meleeAxe = thisEntity:FindAbilityByName("troll_warlord_berserkers_rage")

	if meleeAxe:GetToggleState() == false then
		meleeAxe:ToggleAbility()
	end	

	thisEntity.wAxes = thisEntity:FindAbilityByName( "troll_warlord_whirling_axes_melee" )
	thisEntity.wAxesAcquireRange = 300

	ExecuteOrderFromTable({
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.wAxes:entindex(),
		})

	thisEntity.trance = thisEntity:FindAbilityByName( "troll_warlord_battle_trance" )
	thisEntity.tranceAcquireRange = 900

	thisEntity.abyssal = thisEntity:FindItemInInventory("item_horde_abyssal_blade")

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

	local hEnemies = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.wAxesAcquireRange )
	local hTarget = GetRandomUnique( hEnemies )

	local hEnemies_2 = GetRealVisibleEnemyHeroesInRange( thisEntity, thisEntity.tranceAcquireRange )
	local hTarget_2 = GetRandomUnique( hEnemies_2 )

	local hEnemies_3 = GetRealVisibleEnemyHeroesInRange( thisEntity, 600 )
	local hTarget_3 = GetRandomUnique( hEnemies_3 )

	if self.aggro == true and self.target:IsAlive() then
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
			UnitIndex = thisEntity:entindex(),
			TargetIndex = self.target:entindex()
		}
	elseif hTarget_3 and thisEntity.abyssal:IsFullyCastable() then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = thisEntity.abyssal:entindex(),
			TargetIndex = hTarget_3:entindex(),
		}
		self.aggro = true
		self.target = hTarget_3
		Timers:CreateTimer(6, function()
			self.aggro = false
		end)
	elseif hTarget and thisEntity.wAxes:IsFullyCastable() then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.wAxes:entindex(),
		}
	elseif hTarget_2 and thisEntity.trance:IsFullyCastable() and thisEntity:CanEntityBeSeenByMyTeam(hTarget_2) and thisEntity:GetHealth() < ( thisEntity:GetMaxHealth() * 0.25 ) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.trance:entindex(),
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
