require( "AI/Horde_Core" )
require( "AI/Horde_SpellCasting" )

behaviorSystem = {}

SpellPriority = {
	5,4,3,2
}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )
	RandomizeBehavior()
	thisEntity.NextCast = -1
	thisEntity.shivasFx = "particles/econ/events/ti9/shivas_guard_ti9_active.vpcf"
	thisEntity.shivasImpactFx = "particles/econ/events/ti9/shivas_guard_ti9_impact.vpcf"
	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorGammaRay, BehaviorMindControl, BehaviorSummon, BehaviorTorrents, BehaviorShiva } )
end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsControllableByAnyPlayer() or GameRules.GameIsFinished then
		return nil
	end
	return behaviorSystem:Think()
end

function RandomizeBehavior()
	local order = {5,4,3,2}
	local newOrder = {}
	for i = 1, #SpellPriority do
		local j = math.random(1, #order)
		table.insert(newOrder, i, order[j])
		table.remove(order, j)	
	end
	--DeepPrintTable(newOrder)
	for i = 1, #SpellPriority do
		SpellPriority[i] = newOrder[i]
	end
	
	if SpellPriority[4] == 5 then
		RandomizeBehavior()
	end
end


--------------------------------------------------------------------------------------------------------
BehaviorAttackAncient = {}

function BehaviorAttackAncient:Evaluate()
	return 1
end

function BehaviorAttackAncient:Begin()
	local hAncient = Entities:FindByName( nil, "dota_defenders_fort" )
	if not hAncient then return nil end
	local towers = FindUnitsInRadius(DOTA_TEAM_BADGUYS, hAncient:GetOrigin(), nil, 7000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	local orders = nil

	if hAncient ~= nil and not hAncient:IsInvulnerable() then
		orders =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
			Position = hAncient:GetOrigin()+Vector(350,350,0)
		}
	else
		for _, tower in pairs(towers) do
			if tower:IsTower() and not tower:IsInvulnerable() then
				orders =
				{
					UnitIndex = thisEntity:entindex(),
					OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
					Position = tower:GetOrigin()
				}
				break
			end
		end
	end
	return orders
end

BehaviorAttackAncient.Continue = BehaviorAttackAncient.Begin

--------------------------------------------------------------------------------------------------------

BehaviorGammaRay = {}
BehaviorGammaRay.cooldown = -1

function BehaviorGammaRay:Evaluate()
	local desire = 0

	self.gammaRayAbility = thisEntity:FindAbilityByName( "lifeform_gamma_ray" )
	if self.gammaRayAbility and self.gammaRayAbility:IsFullyCastable() and GameRules:GetGameTime() >= thisEntity.NextCast and GameRules:GetGameTime() >= self.cooldown then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1400, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies * SpellPriority[1] + 1
		end
	end
	return desire
end

function BehaviorGammaRay:Begin()
		
	if self.gammaRayAbility and self.gammaRayAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.gammaRayAbility:entindex()
			}
		thisEntity.NextCast = GameRules:GetGameTime() + 10
		self.cooldown = GameRules:GetGameTime() + 44
		return order
	end

	return nil
end

BehaviorGammaRay.Continue = BehaviorGammaRay.Begin

--------------------------------------------------------------------------------------------------------

BehaviorMindControl = {}
BehaviorMindControl.cooldown = -1

function BehaviorMindControl:Evaluate()
	local desire = 0

	self.mindControlAbility = thisEntity:FindAbilityByName( "lifeform_mind_control" )
	if self.mindControlAbility and self.mindControlAbility:IsFullyCastable() and GameRules:GetGameTime() >= thisEntity.NextCast and GameRules:GetGameTime() >= self.cooldown then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies * SpellPriority[2] + 1
		end
	end
	return desire
end

function BehaviorMindControl:Begin()
	if self.mindControlAbility and self.mindControlAbility:IsFullyCastable() then
		local hTarget = StrongestEnemyHeroInRange( thisEntity, 1300 )
		if not hTarget then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.mindControlAbility:entindex(),
				TargetIndex = hTarget:entindex()
			}
		thisEntity.NextCast = GameRules:GetGameTime() + 10
		self.cooldown = GameRules:GetGameTime() + 44
		return order
	end

	return nil
end

BehaviorMindControl.Continue = BehaviorMindControl.Begin

--------------------------------------------------------------------------------------------------------

BehaviorSummon = {}
BehaviorSummon.cooldown = -1

function BehaviorSummon:Evaluate()
	local desire = 0

	self.summonAbility = thisEntity:FindAbilityByName( "lifeform_summon_sentinel" )
	if self.summonAbility and self.summonAbility:IsFullyCastable() and GameRules:GetGameTime() >= thisEntity.NextCast and GameRules:GetGameTime() >= self.cooldown then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1500, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies * SpellPriority[3] + 1
		end
	end
	return desire
end

function BehaviorSummon:Begin()
	if self.summonAbility and self.summonAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.summonAbility:entindex()
			}
		thisEntity.NextCast = GameRules:GetGameTime() + 10
		self.cooldown = GameRules:GetGameTime() + 44
		return order
	end

	return nil
end

BehaviorSummon.Continue = BehaviorSummon.Begin

--------------------------------------------------------------------------------------------------------

BehaviorTorrents = {}
BehaviorTorrents.cooldown = -1

function BehaviorTorrents:Evaluate()
	local desire = 0

	self.torrentsAbility = thisEntity:FindAbilityByName( "lifeform_torrents" )
	if self.torrentsAbility and self.torrentsAbility:IsFullyCastable() and GameRules:GetGameTime() >= thisEntity.NextCast and GameRules:GetGameTime() >= self.cooldown then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1500, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies * SpellPriority[4] + 1
		end
	end
	return desire
end

function BehaviorTorrents:Begin()
	if self.torrentsAbility and self.torrentsAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.torrentsAbility:entindex()
		}
		thisEntity.NextCast = GameRules:GetGameTime() + 14
		self.cooldown = GameRules:GetGameTime() + 44
		return order
	end

	return nil
end

BehaviorTorrents.Continue = BehaviorTorrents.Begin

--------------------------------------------------------------------------------------------------------

BehaviorShiva = {}

function BehaviorShiva:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_veil_shivas" then
			self.ShivasAbility = item
		end
	end
	if self.ShivasAbility and self.ShivasAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*2 + 1
		end
	end
	

	return desire
end

function BehaviorShiva:Begin()
	if self.ShivasAbility and self.ShivasAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.ShivasAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorShiva.Continue = BehaviorShiva.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorGammaRay, BehaviorMindControl, BehaviorSummon, BehaviorTorrents, BehaviorShiva }