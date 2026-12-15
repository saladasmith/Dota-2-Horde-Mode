LinkLuaModifier( "modifier_generic_animation_translate_leshrac_torment", "generic/modifier_generic_animation_translate_leshrac_torment", LUA_MODIFIER_MOTION_NONE )

require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate_leshrac_torment", {} )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )
	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorVeil, BehaviorSplitEarth, BehaviorLightningStorm, BehaviorDiabolicEdict, BehaviorPulseNova, BehaviorBloodstone } )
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

BehaviorVeil = {}

function BehaviorVeil:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_veil_of_discord" then
			self.VeilOfDiscordAbility = item
		end
	end
	if self.VeilOfDiscordAbility and self.VeilOfDiscordAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 850, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end		
	end
	

	return desire
end

function BehaviorVeil:Begin()
	if self.VeilOfDiscordAbility and self.VeilOfDiscordAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.VeilOfDiscordAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorVeil.Continue = BehaviorVeil.Begin

--------------------------------------------------------------------------------------------------------

BehaviorSplitEarth = {}

function BehaviorSplitEarth:Evaluate()
	local desire = 0

	self.splitEarthAbility = thisEntity:FindAbilityByName( "leshrac_split_earth" )
	if self.splitEarthAbility and self.splitEarthAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorSplitEarth:Begin()
	if self.splitEarthAbility and self.splitEarthAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
				AbilityIndex = self.splitEarthAbility:entindex(),
				Position = hTarget:GetOrigin(),
			}
		return order
	end

	return nil
end

BehaviorSplitEarth.Continue = BehaviorSplitEarth.Begin

--------------------------------------------------------------------------------------------------------

BehaviorDiabolicEdict = {}

function BehaviorDiabolicEdict:Evaluate()
	local desire = 0

	self.diabolicEdictAbility = thisEntity:FindAbilityByName( "diabolic_edict_boss" )
	if self.diabolicEdictAbility and self.diabolicEdictAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorDiabolicEdict:Begin()
	if self.diabolicEdictAbility and self.diabolicEdictAbility:IsFullyCastable() then
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.diabolicEdictAbility:entindex(),
			}
		return order
	end

	return nil
end

BehaviorDiabolicEdict.Continue = BehaviorDiabolicEdict.Begin

--------------------------------------------------------------------------------------------------------

BehaviorLightningStorm = {}

function BehaviorLightningStorm:Evaluate()
	local desire = 0

	self.lightningStormAbility = thisEntity:FindAbilityByName( "leshrac_lightning_storm" )
	if self.lightningStormAbility and self.lightningStormAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 600, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end

	return desire
end

function BehaviorLightningStorm:Begin()
	if self.lightningStormAbility and self.lightningStormAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.lightningStormAbility:entindex(),
				TargetIndex = hTarget:entindex(),
			}
		return order
	end

	return nil
end

BehaviorLightningStorm.Continue = BehaviorLightningStorm.Begin

--------------------------------------------------------------------------------------------------------

BehaviorPulseNova = {}

function BehaviorPulseNova:Evaluate()
	local desire = 0

	self.pulseNovaAbility = thisEntity:FindAbilityByName( "disco_pony_pulse_nova" )
	if self.pulseNovaAbility and self.pulseNovaAbility:IsFullyCastable() and self.pulseNovaAbility:GetToggleState() == false then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 85 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies + 1
			end
		end
	end

	return desire
end

function BehaviorPulseNova:Begin()
	if self.pulseNovaAbility and self.pulseNovaAbility:IsFullyCastable() and self.pulseNovaAbility:GetToggleState() == false then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TOGGLE,
			AbilityIndex = self.pulseNovaAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorPulseNova.Continue = BehaviorPulseNova.Begin

--------------------------------------------------------------------------------------------------------

BehaviorBloodstone = {}

function BehaviorBloodstone:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_bloodstone" then
			self.BloodstoneAbility = item
		end
	end
	if self.BloodstoneAbility and self.BloodstoneAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 2000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( thisEntity:GetHealthPercent() < 60 ) then
			if ( #enemies >= 0 )  then
				desire = #enemies + 1
			end
		end
	end
	

	return desire
end

function BehaviorBloodstone:Begin()
	if self.BloodstoneAbility and self.BloodstoneAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.BloodstoneAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorBloodstone.Continue = BehaviorBloodstone.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = {  BehaviorAttackAncient, BehaviorVeil, BehaviorSplitEarth, BehaviorLightningStorm, BehaviorDiabolicEdict, BehaviorPulseNova, BehaviorBloodstone }