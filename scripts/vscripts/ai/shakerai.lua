require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )

	thisEntity.blinkStartFx = "particles/econ/events/ti6/blink_dagger_start_ti6_lvl2.vpcf"
	thisEntity.blinkEndFx = "particles/econ/events/ti6/blink_dagger_end_ti6_lvl2.vpcf"

	thisEntity.Slam = thisEntity:FindAbilityByName("earthshaker_echo_slam")
	thisEntity.Totem = thisEntity:FindAbilityByName("earthshaker_enchant_totem")
	thisEntity.Fissure = thisEntity:FindAbilityByName("earthshaker_fissure")

	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorBlink, BehaviorSlam, BehaviorFissure, BehaviorTotem, BehaviorForce } )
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
		if item and item:GetAbilityName() == "item_horde_blink" then
			self.BlinkAbility = item
		end
	end
	if self.BlinkAbility and self.BlinkAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1200, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*2 + 5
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

		return order
	end

	return nil
end

BehaviorBlink.Continue = BehaviorBlink.Begin

--------------------------------------------------------------------------------------------------------

BehaviorSlam = {}

function BehaviorSlam:Evaluate()
	local desire = 0

	self.clapAbility = thisEntity:FindAbilityByName( "earthshaker_echo_slam" )
	if self.clapAbility and self.clapAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 360, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*2 + 2
		end
	end

	return desire
end

function BehaviorSlam:Begin()
	if self.clapAbility and self.clapAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.clapAbility:entindex(),
				Queue = false,
			}
		return order
	end

	return nil
end

BehaviorSlam.Continue = BehaviorSlam.Begin

--------------------------------------------------------------------------------------------------------

BehaviorFissure = {}

function BehaviorFissure:Evaluate()
	local desire = 0

	self.fissureAbility = thisEntity:FindAbilityByName( "earthshaker_fissure" )
	if self.fissureAbility and self.fissureAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorFissure:Begin()
	if self.fissureAbility and self.fissureAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
				AbilityIndex = self.fissureAbility:entindex(),
				Position = hTarget:GetOrigin(),
				Queue = false,
			}
		return order
	end

	return nil
end

BehaviorFissure.Continue = BehaviorFissure.Begin

--------------------------------------------------------------------------------------------------------

BehaviorTotem = {}

function BehaviorTotem:Evaluate()
	local desire = 0

	self.enchantTotemAbility = thisEntity:FindAbilityByName( "earthshaker_enchant_totem" )
	if self.enchantTotemAbility and self.enchantTotemAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorTotem:Begin()
	if self.enchantTotemAbility and self.enchantTotemAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.enchantTotemAbility:entindex(),
				Queue = false,
			}
		return order
	end

	return nil
end

BehaviorTotem.Continue = BehaviorTotem.Begin

--------------------------------------------------------------------------------------------------------


BehaviorForce = {}

function BehaviorForce:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_force_staff" then
			self.ForceAbility = item
		end
	end

	if self.ForceAbility and self.ForceAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 850, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then

			for _, hEnemy in pairs(enemies) do
				local flLength = (hEnemy:GetAbsOrigin() - thisEntity:GetAbsOrigin()):Length2D()
				local vDirection = (thisEntity:GetAbsOrigin() - hEnemy:GetAbsOrigin()):Normalized()
				local flDot = hEnemy:GetForwardVector():Dot(vDirection)

				if flLength > 300 and flDot > 0.8 then
					if thisEntity.Slam:IsFullyCastable() or thisEntity.Fissure:IsFullyCastable() or thisEntity.Totem:IsFullyCastable() then
						desire = #enemies*2 + 4
						break
					end
				end
			end
			
		end		
	end
	

	return desire
end

function BehaviorForce:Begin()
	if self.ForceAbility and self.ForceAbility:IsFullyCastable() then
		local hTarget = nil

		local hEnemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 850, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false )

		for _, hEnemy in pairs(hEnemies) do
			local flLength = (hEnemy:GetAbsOrigin() - thisEntity:GetAbsOrigin()):Length2D()
			local vDirection = (thisEntity:GetAbsOrigin() - hEnemy:GetAbsOrigin()):Normalized()
			local flDot = hEnemy:GetForwardVector():Dot(vDirection)

			if flLength > 300 and flDot > 0.8 then
				hTarget = hEnemy
				break
			end
		end

		if not hTarget then return end
			
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = self.ForceAbility:entindex(),
			TargetIndex = hTarget:entindex(),
			Queue = false,
		}

		return order
	end

	return nil
end

BehaviorForce.Continue = BehaviorForce.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorBlink, BehaviorSlam, BehaviorFissure, BehaviorTotem, BehaviorForce }