require( "AI/Horde_Core" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )
	

	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate", {} )

	local meleeAxe = thisEntity:FindAbilityByName("troll_warlord_berserkers_rage")

	if meleeAxe:GetToggleState() == false then
		meleeAxe:ToggleAbility()
	end	

	thisEntity.wAxes = thisEntity:FindAbilityByName( "jahrakal_whirling_axes_melee" )
	thisEntity.wAxesAcquireRange = 300

	ExecuteOrderFromTable({
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = thisEntity.wAxes:entindex(),
		})

	thisEntity.Focused = false
	thisEntity.FocusedTarget = nil

	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorWhirlingAxes, BehaviorBattleTrance, BehaviorAbyssal, BehaviorFocusTarget, BehaviorBKB } )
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

BehaviorWhirlingAxes = {}

function BehaviorWhirlingAxes:Evaluate()
	local desire = 0

	self.whirlingAxesAbility = thisEntity:FindAbilityByName( "jahrakal_whirling_axes_melee" )
	if self.whirlingAxesAbility and self.whirlingAxesAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 450, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end
	return desire
end

function BehaviorWhirlingAxes:Begin()
	if self.whirlingAxesAbility and self.whirlingAxesAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.whirlingAxesAbility:entindex(),
			}
		return order
	end

	return nil
end

BehaviorWhirlingAxes.Continue = BehaviorWhirlingAxes.Begin

--------------------------------------------------------------------------------------------------------

BehaviorBattleTrance = {}

function BehaviorBattleTrance:Evaluate()
	local desire = 0

	self.battleTranceAbility = thisEntity:FindAbilityByName( "troll_warlord_battle_trance" )
	if self.battleTranceAbility and self.battleTranceAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1200, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 30 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies*5 + 1
			end
		end
	end
	return desire
end

function BehaviorBattleTrance:Begin()
	if self.battleTranceAbility and self.battleTranceAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.battleTranceAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorBattleTrance.Continue = BehaviorBattleTrance.Begin

--------------------------------------------------------------------------------------------------------

BehaviorAbyssal = {}

function BehaviorAbyssal:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_horde_abyssal_blade" then
			self.AbyssalBladeAbility = item
		end
	end
	if self.AbyssalBladeAbility and self.AbyssalBladeAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 90 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies*4 + 1
			end
		end
	end
	
	return desire
end

function BehaviorAbyssal:Begin()
	if self.AbyssalBladeAbility and self.AbyssalBladeAbility:IsFullyCastable() then
		local hTarget = HordeAICore:WeakestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = self.AbyssalBladeAbility:entindex(),
			TargetIndex = hTarget:entindex(),
			Queue = false,
		}

		thisEntity.Focused = true
		thisEntity.FocusedTarget = hTarget
		Timers:CreateTimer(5, function() 
			thisEntity.Focused = false 
			thisEntity.FocusedTarget = nil
			if thisEntity and not thisEntity:IsNull() and thisEntity:IsAlive() then thisEntity:Stop() end
		end)

		return order
	end

	return nil
end

BehaviorAbyssal.Continue = BehaviorAbyssal.Begin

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
		}
	end
	return orders
end

BehaviorFocusTarget.Continue = BehaviorFocusTarget.Begin

--------------------------------------------------------------------------------------------------------

BehaviorBKB = {}

function BehaviorBKB:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_king_slayer" then
			self.BkbAbility = item
		end
	end
	if self.BkbAbility and self.BkbAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 900, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 50 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies*2 + 3
			end
		end
	end
	

	return desire
end

function BehaviorBKB:Begin()
	if self.BkbAbility and self.BkbAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.BkbAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorBKB.Continue = BehaviorBKB.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorWhirlingAxes, BehaviorBattleTrance, BehaviorAbyssal, BehaviorFocusTarget, BehaviorBKB }