require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity.pitPosition = Vector(-1202.658203, 4927.591797, 165.840820)
	thisEntity.defaultMoveSpeed = 270
	thisEntity.isOutside = false
	thisEntity.NextRefresh = GameRules:GetGameTime() + 2

	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )
	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorGuardPit, BehaviorDisruption,  BehaviorDemonicPurge } )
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
	local demon = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity.pitPosition, nil, 700, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
	if ( #demon >= 0 )  then
		for _,unit in pairs(demon) do
			if unit ~= nil and unit:GetUnitName() == "npc_dota_creature_map_boss_2" then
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
		Position = pit
	}
	return orders
end

BehaviorGuardPit.Continue = BehaviorGuardPit.Begin

--------------------------------------------------------------------------------------------------------

BehaviorDisruption = {}

function BehaviorDisruption:Evaluate()
	local desire = 0

	self.disruptionAbility = thisEntity:FindAbilityByName( "boss_inner_demon_disruption" )
	if self.disruptionAbility and self.disruptionAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorDisruption:Begin()
	if self.disruptionAbility and self.disruptionAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 800 )
		if not thisEntity:CanEntityBeSeenByMyTeam(hTarget) then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.disruptionAbility:entindex(),
				TargetIndex = hTarget:entindex(),
			}
		return order
	end

	return nil
end

BehaviorDisruption.Continue = BehaviorDisruption.Begin

--------------------------------------------------------------------------------------------------------

BehaviorDemonicPurge = {}

function BehaviorDemonicPurge:Evaluate()
	local desire = 0

	self.demonicPurgeAbility = thisEntity:FindAbilityByName( "inner_demon_purge" )
	if self.demonicPurgeAbility and self.demonicPurgeAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorDemonicPurge:Begin()
	if self.demonicPurgeAbility and self.demonicPurgeAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 800 )
		if not thisEntity:CanEntityBeSeenByMyTeam(hTarget) then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.demonicPurgeAbility:entindex(),
				TargetIndex = hTarget:entindex(),
			}
		return order
	end

	return nil
end

BehaviorDemonicPurge.Continue = BehaviorDemonicPurge.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = {  BehaviorGuardPit, BehaviorDisruption, BehaviorDemonicPurge }