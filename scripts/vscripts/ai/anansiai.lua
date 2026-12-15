require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 1 )

	thisEntity.Focused = false
	thisEntity.FocusedTarget = nil

	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorBind, BehaviorHunger, BehaviorNullifier, BehaviorSpinWeb, BehaviorFocusTarget } )
end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsControllableByAnyPlayer() or GameRules.GameIsFinished then
		if not thisEntity:IsAlive() then
			local hUnits = Entities:FindAllByClassname("npc_dota_broodmother_web")
			for _, hUnit in pairs(hUnits) do
				if not hUnit:IsOwnedByAnyPlayer() then
					UTIL_Remove(hUnit)
				end
			end
		end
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
			Position = hAncient:GetOrigin()+Vector(350,350,0),
			Queue = false,
		}
	else
		for _, tower in pairs(towers) do
			if tower:IsTower() and not tower:IsInvulnerable() then
				orders =
				{
					UnitIndex = thisEntity:entindex(),
					OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
					Position = tower:GetOrigin(),
					Queue = false,
				}
				break
			end
		end
	end
	return orders
end

BehaviorAttackAncient.Continue = BehaviorAttackAncient.Begin

--------------------------------------------------------------------------------------------------------

BehaviorBind = {}

function BehaviorBind:Evaluate()
	local desire = 0

	self.bindAbility = thisEntity:FindAbilityByName( "grimstroke_horde_soul_chain" )
	if self.bindAbility and self.bindAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 900, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies > 1 )  then
			desire = #enemies*2 + 1
		end
	end

	return desire
end

function BehaviorBind:Begin()
	if self.bindAbility and self.bindAbility:IsFullyCastable() then
		local hTarget = HordeAICore:WeakestEnemyHeroInRange( thisEntity, 900 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = self.bindAbility:entindex(),
			TargetIndex = hTarget:entindex(),
		}

		if thisEntity.Focused ~= true then
			thisEntity.Focused = true
			thisEntity.FocusedTarget = hTarget
			Timers:CreateTimer(5, function() 
				thisEntity.Focused = false 
				thisEntity.FocusedTarget = nil
				if thisEntity and not thisEntity:IsNull() and thisEntity:IsAlive() then thisEntity:Stop() end
			end)
		else
			thisEntity.FocusedTarget = hTarget
		end
		return order
	end

	return nil
end

BehaviorBind.Continue = BehaviorBind.Begin

--------------------------------------------------------------------------------------------------------

BehaviorNullifier = {}

function BehaviorNullifier:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_nullifier" then
			self.NullifiErabiLity = item
		end
	end
	if self.NullifiErabiLity and self.NullifiErabiLity:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 660, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 85 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies*4 + 1
			end
		end
	end
	
	return desire
end

function BehaviorNullifier:Begin()
	if self.NullifiErabiLity and self.NullifiErabiLity:IsFullyCastable() then
		local hTarget = HordeAICore:WeakestEnemyHeroInRange( thisEntity, 660 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = self.NullifiErabiLity:entindex(),
			TargetIndex = hTarget:entindex(),
			Queue = false,
		}

		if thisEntity.Focused ~= true then
			thisEntity.Focused = true
			thisEntity.FocusedTarget = hTarget
			Timers:CreateTimer(5, function() 
				thisEntity.Focused = false 
				thisEntity.FocusedTarget = nil
				if thisEntity and not thisEntity:IsNull() and thisEntity:IsAlive() then thisEntity:Stop() end
			end)
		else
			thisEntity.FocusedTarget = hTarget
		end

		return order
	end

	return nil
end

BehaviorNullifier.Continue = BehaviorNullifier.Begin

--------------------------------------------------------------------------------------------------------

BehaviorHunger = {}

function BehaviorHunger:Evaluate()
	local desire = 0

	self.hungerAbility = thisEntity:FindAbilityByName( "anansi_hunger" )
	if self.hungerAbility and self.hungerAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 900, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 75 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies*3 + 1
			end
		end
	end

	return desire
end

function BehaviorHunger:Begin()
	if self.hungerAbility and self.hungerAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.hungerAbility:entindex(),
			Queue = false,
		}

		return order
	end

	return nil
end

BehaviorHunger.Continue = BehaviorHunger.Begin

--------------------------------------------------------------------------------------------------------

BehaviorSpinWeb = {}

function BehaviorSpinWeb:Evaluate()
	local desire = 0

	self.spinWebAbility = thisEntity:FindAbilityByName( "broodmother_spin_web" )
	if self.spinWebAbility and self.spinWebAbility:IsFullyCastable() and not thisEntity:HasModifier("modifier_broodmother_spin_web") then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorSpinWeb:Begin()
	if self.spinWebAbility and self.spinWebAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
				AbilityIndex = self.spinWebAbility:entindex(),
				Position = thisEntity:GetAbsOrigin() + thisEntity:GetForwardVector() * 400,
				Queue = false,
			}
		return order
	end

	return nil
end

BehaviorSpinWeb.Continue = BehaviorSpinWeb.Begin

--------------------------------------------------------------------------------------------------------
BehaviorFocusTarget = {}

function BehaviorFocusTarget:Evaluate()
	local desire = 0

	if thisEntity.Focused == true then
		desire = 4
	end
	return desire
end

function BehaviorFocusTarget:Begin()
	local orders = nil

	if thisEntity.Focused == true and thisEntity.FocusedTarget and thisEntity.FocusedTarget:IsAlive() then
		orders =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
			TargetIndex = thisEntity.FocusedTarget:entindex(),
			Queue = false,
		}
	end
	return orders
end

BehaviorFocusTarget.Continue = BehaviorFocusTarget.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorBind, BehaviorHunger, BehaviorNullifier, BehaviorSpinWeb, BehaviorFocusTarget }