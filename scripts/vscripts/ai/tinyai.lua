LinkLuaModifier( "modifier_generic_animation_translate_tiny_tree", 	"generic/modifier_generic_animation_translate_tiny_tree", LUA_MODIFIER_MOTION_NONE )

require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.2 )

	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate_tiny_tree", {} )

	thisEntity.nBaseSpeed = thisEntity:GetBaseMoveSpeed()

	local hVendetta = thisEntity:FindAbilityByName("nyx_assassin_vendetta") or thisEntity:FindAbilityByName("tiny_boss_vendetta_endless")
	hVendetta:SetLevel(1)

	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorVendetta, BehaviorAvalanche, BehaviorToss, BehaviorFocusTarget, BehaviorMeteors } )
end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsControllableByAnyPlayer() or GameRules.GameIsFinished then
		return nil
	end
	return behaviorSystem:Think()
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

BehaviorVendetta = {}

function BehaviorVendetta:Evaluate()
	local desire = 0

	self.vendettaAbility = thisEntity:FindAbilityByName( "nyx_assassin_vendetta" )
	if self.vendettaAbility and self.vendettaAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*6 + 2
		end
	end

	return desire
end

function BehaviorVendetta:Begin()
	if self.vendettaAbility and self.vendettaAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.vendettaAbility:entindex(),
		}

		return order
	end

	return nil
end

BehaviorVendetta.Continue = BehaviorVendetta.Begin

--------------------------------------------------------------------------------------------------------

BehaviorAvalanche = {}

function BehaviorAvalanche:Evaluate()
	local desire = 0

	if thisEntity:HasModifier("modifier_nyx_assassin_vendetta") then
		thisEntity:SetBaseMoveSpeed(550)
		return desire
	else
		thisEntity:SetBaseMoveSpeed(thisEntity.nBaseSpeed)
	end

	self.avalancheAbility = thisEntity:FindAbilityByName( "tiny_avalanche" )
	if self.avalancheAbility and self.avalancheAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*5 + 1
		end
	end

	return desire
end

function BehaviorAvalanche:Begin()
	if self.avalancheAbility and self.avalancheAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
			AbilityIndex = self.avalancheAbility:entindex(),
			Position = hTarget:GetOrigin(),
			Queue = false
		}
		return order
	end

	return nil
end

BehaviorAvalanche.Continue = BehaviorAvalanche.Begin

--------------------------------------------------------------------------------------------------------

BehaviorToss = {}

function BehaviorToss:Evaluate()
	local desire = 0

	if thisEntity:HasModifier("modifier_nyx_assassin_vendetta") then
		thisEntity:SetBaseMoveSpeed(550)
		return desire
	else
		thisEntity:SetBaseMoveSpeed(thisEntity.nBaseSpeed)
	end

	self.tossAbility = thisEntity:FindAbilityByName( "tiny_toss" )
	if self.tossAbility and self.tossAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 400, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*4 + 1
		end
	end

	return desire
end

function BehaviorToss:Begin()
	if self.tossAbility and self.tossAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = self.tossAbility:entindex(),
			TargetIndex = hTarget:entindex(),
			Queue = false
		}
		return order
	end

	return nil
end

BehaviorToss.Continue = BehaviorToss.Begin

--------------------------------------------------------------------------------------------------------

BehaviorFocusTarget = {}

function BehaviorFocusTarget:Evaluate()
	local desire = 0

	if thisEntity:HasModifier("modifier_nyx_assassin_vendetta") and HordeAICore:WeakestVisibleEnemyHeroInRange( thisEntity, -1 ) then
		desire = 100
	end

	return desire
end

function BehaviorFocusTarget:Begin()
	local orders = nil

	local hTarget = HordeAICore:WeakestVisibleEnemyHeroInRange( thisEntity, -1 )
	if not hTarget then return nil end

	orders =
	{
		UnitIndex = thisEntity:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
		TargetIndex = hTarget:entindex(),
	}

	return orders
end

BehaviorFocusTarget.Continue = BehaviorFocusTarget.Begin

--------------------------------------------------------------------------------------------------------

BehaviorMeteors = {}

function BehaviorMeteors:Evaluate()
	local desire = 0

	self.meteorAbility = thisEntity:FindAbilityByName( "tiny_boss_meteor_rain" )
	if self.meteorAbility and self.meteorAbility:IsFullyCastable() and thisEntity:GetHealthPercent() <= 65 then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*10 + 2
		end
	end

	return desire
end

function BehaviorMeteors:Begin()
	if self.meteorAbility and self.meteorAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.meteorAbility:entindex(),
		}

		return order
	end

	return nil
end

BehaviorMeteors.Continue = BehaviorMeteors.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorVendetta, BehaviorAvalanche, BehaviorToss, BehaviorFocusTarget, BehaviorMeteors }