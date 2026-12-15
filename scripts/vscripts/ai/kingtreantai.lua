require( "AI/Horde_Core" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )


	thisEntity.Focused = false
	thisEntity.FocusedTarget = nil

	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorSprout, BehaviorLivingArmor, BehaviorFocusTarget } )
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

BehaviorSprout = {}

function BehaviorSprout:Evaluate()
	local desire = 0

	self.sproutAbility = thisEntity:FindAbilityByName( "furion_sprout" )
	if self.sproutAbility and self.sproutAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 450, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end
	return desire
end

function BehaviorSprout:Begin()
	if self.sproutAbility and self.sproutAbility:IsFullyCastable() then
		local hTarget = HordeAICore:WeakestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = self.sproutAbility:entindex(),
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

BehaviorSprout.Continue = BehaviorSprout.Begin

--------------------------------------------------------------------------------------------------------

BehaviorLivingArmor = {}

function BehaviorLivingArmor:Evaluate()
	local desire = 0

	self.livingArmorAbility = thisEntity:FindAbilityByName( "boss_treant_living_armor" )
	if self.livingArmorAbility and self.livingArmorAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 900, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 75 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies*3 + 1
			end
		end
	end

	return desire
end

function BehaviorLivingArmor:Begin()
	if self.livingArmorAbility and self.livingArmorAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.livingArmorAbility:entindex(),
				TargetIndex = thisEntity:entindex(),
			}
		return order
	end

	return nil
end

BehaviorLivingArmor.Continue = BehaviorLivingArmor.Begin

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

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorSprout, BehaviorLivingArmor, BehaviorFocusTarget }