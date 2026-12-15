require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )

	thisEntity.Focused = false
	thisEntity.FocusedTarget = nil
	thisEntity.blinkStartFx = "particles/econ/events/ti6/blink_dagger_start_ti6_lvl2.vpcf"
	thisEntity.blinkEndFx = "particles/econ/events/ti6/blink_dagger_end_ti6_lvl2.vpcf"

	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorBlink, BehaviorHoofStomp, BehaviorDoubleEdge, BehaviorBlademail, BehaviorFocusTarget } )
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

BehaviorBlink = {}

function BehaviorBlink:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_horde_blink_2" then
			self.BlinkAbility = item
		end
	end
	if self.BlinkAbility and self.BlinkAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1200, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*6 + 3
		end		
	end
	

	return desire
end

function BehaviorBlink:Begin()
	if self.BlinkAbility and self.BlinkAbility:IsFullyCastable() then
		local hTarget = HordeAICore:WeakestEnemyHeroInRange( thisEntity, 1200 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
			AbilityIndex = self.BlinkAbility:entindex(),
			Position = hTarget:GetOrigin(),
			Queue = false,
		}

		thisEntity.Focused = true
		thisEntity.FocusedTarget = hTarget
		Timers:CreateTimer(4, function() 
			thisEntity.Focused = false 
			thisEntity.FocusedTarget = nil
			if thisEntity and not thisEntity:IsNull() and thisEntity:IsAlive() then thisEntity:Stop() end
		end)

		return order
	end

	return nil
end

BehaviorBlink.Continue = BehaviorBlink.Begin

--------------------------------------------------------------------------------------------------------

BehaviorHoofStomp = {}

function BehaviorHoofStomp:Evaluate()
	local desire = 0

	self.hoofStompAbility = thisEntity:FindAbilityByName( "centaur_boss_hoof_stomp" )
	if self.hoofStompAbility and self.hoofStompAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*6 + 2
		end
	end

	return desire
end

function BehaviorHoofStomp:Begin()
	if self.hoofStompAbility and self.hoofStompAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.hoofStompAbility:entindex(),
			}
		return order
	end

	return nil
end

BehaviorHoofStomp.Continue = BehaviorHoofStomp.Begin

--------------------------------------------------------------------------------------------------------

BehaviorDoubleEdge = {}

function BehaviorDoubleEdge:Evaluate()
	local desire = 0

	self.doubleEdgeAbility = thisEntity:FindAbilityByName( "centaur_boss_double_edge" )
	if self.doubleEdgeAbility and self.doubleEdgeAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*6 + 1
		end
	end

	return desire
end

function BehaviorDoubleEdge:Begin()
	if self.doubleEdgeAbility and self.doubleEdgeAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.doubleEdgeAbility:entindex(),
				TargetIndex = hTarget:entindex(),
			}
		return order
	end

	return nil
end

BehaviorDoubleEdge.Continue = BehaviorDoubleEdge.Begin

--------------------------------------------------------------------------------------------------------

BehaviorBlademail = {}

function BehaviorBlademail:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_blade_mail" then
			self.bladeMailAbility = item
		end
	end
	if self.bladeMailAbility and self.bladeMailAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 2000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 60 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies*10 + 2 
			end
		end
	end

	return desire
end

function BehaviorBlademail:Begin()
	if self.bladeMailAbility and self.bladeMailAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.bladeMailAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorBlademail.Continue = BehaviorBlademail.Begin

--------------------------------------------------------------------------------------------------------

BehaviorFocusTarget = {}

function BehaviorFocusTarget:Evaluate()
	local desire = 0

	if thisEntity.Focused == true then
		desire = 1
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
		}
	end
	return orders
end

BehaviorFocusTarget.Continue = BehaviorFocusTarget.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = {  BehaviorAttackAncient, BehaviorBlink, BehaviorHoofStomp, BehaviorDoubleEdge, BehaviorBlademail, BehaviorFocusTarget }