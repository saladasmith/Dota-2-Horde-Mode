LinkLuaModifier( "modifier_generic_animation_translate_lc_arcana", "generic/modifier_generic_animation_translate_lc_arcana", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_generic_animation_translate_lc_dualwield", "generic/modifier_generic_animation_translate_lc_dualwield", LUA_MODIFIER_MOTION_NONE )

require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate_lc_arcana", {} )
	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate_lc_dualwield", {} )

	thisEntity.defaultMoveSpeed = 270
	thisEntity.pitPosition = Vector(4184.937500, -1892.781250, 159.998047)
	thisEntity.isOutside = false
	thisEntity.NextRefresh = GameRules:GetGameTime() + 2
	thisEntity.lastDuelTargetElapsed = math.floor(GameRules:GetGameTime())

	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )
	
	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorGuardPit, BehaviorPTA,  BehaviorDuel } )
end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsControllableByAnyPlayer() then
		return nil
	end
	return behaviorSystem:Think()
end


--------------------------------------------------------------------------------------------------------
BehaviorGuardPit = {}

function BehaviorGuardPit:Evaluate()
	local good = false
	local legion = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity.pitPosition, nil, 700, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
	if ( #legion >= 0 )  then
		for _,unit in pairs(legion) do
			if unit ~= nil and unit:GetUnitName() == "npc_dota_creature_map_boss_legion" then
				good = true
				break
			end
		end
	end

	if good ~= true then
		thisEntity.isOutside = true
		thisEntity:SetBaseMoveSpeed(550)
		thisEntity:AddNewModifier(thisEntity, nil, "modifier_jungle_boss_enraged", {duration = -1})
	else
		thisEntity.isOutside = false
		thisEntity:SetBaseMoveSpeed(thisEntity.defaultMoveSpeed)

		if thisEntity:HasModifier("modifier_jungle_boss_enraged") then
			thisEntity:FindModifierByName("modifier_jungle_boss_enraged"):Destroy()
		end
	end

	return 1
end

function BehaviorGuardPit:Begin()
	local pit = thisEntity.pitPosition
	if thisEntity.isOutside == true and GameRules:GetGameTime() > thisEntity.NextRefresh then
		pit = pit + RandomVector(10)
		thisEntity.NextRefresh = GameRules:GetGameTime() + 2
	end
	local orders = 
	{
		UnitIndex = thisEntity:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
		Position = pit,
		Queue = true
	}
	return orders
end

BehaviorGuardPit.Continue = BehaviorGuardPit.Begin

--------------------------------------------------------------------------------------------------------

BehaviorPTA = {}

function BehaviorPTA:Evaluate()
	local desire = 0

	self.ptaAbility = thisEntity:FindAbilityByName( "jungle_commander_pta" )
	if self.ptaAbility and self.ptaAbility:IsFullyCastable() then
		if ( thisEntity:GetHealthPercent() < 85 ) then
			desire = 6
		end
	end

	return desire
end

function BehaviorPTA:Begin()
	if self.ptaAbility and self.ptaAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.ptaAbility:entindex(),
				TargetIndex = thisEntity:entindex(),
			}
		return order
	end

	return nil
end

BehaviorPTA.Continue = BehaviorPTA.Begin

--------------------------------------------------------------------------------------------------------

BehaviorDuel = {}

function BehaviorDuel:Evaluate()
	local desire = 0

	self.duelAbility = thisEntity:FindAbilityByName( "jungle_commander_duel" )
	if self.duelAbility and self.duelAbility:IsFullyCastable() then
		if ( thisEntity:GetHealthPercent() < 30 ) then
			local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
			if ( #enemies >= 0 )  then
				desire = 10
			end
		else
			local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 700, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
			if ( #enemies >= 0 )  then
				for _,enemy in pairs(enemies) do
					if enemy ~= nil then
						if enemy:GetHealthPercent() < 40 then
							desire = 10
							thisEntity.duelTarget = enemy
							thisEntity.lastDuelTargetElapsed = math.floor(GameRules:GetGameTime())
							break
						end
					end
				end
			end
		end
	end

	return desire
end

function BehaviorDuel:Begin()
	if self.duelAbility and self.duelAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 800 )

		if thisEntity.duelTarget ~= nil and math.floor(GameRules:GetGameTime()) < thisEntity.lastDuelTargetElapsed + 2 then
			hTarget = thisEntity.duelTarget 
		end

		if not hTarget then return nil end

		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.duelAbility:entindex(),
				TargetIndex = hTarget:entindex(),
			}
		return order
	end

	return nil
end

BehaviorDuel.Continue = BehaviorDuel.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = {  BehaviorGuardPit, BehaviorPTA, BehaviorDuel }