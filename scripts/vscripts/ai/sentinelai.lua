require( "AI/Horde_Core" )
require( "AI/Horde_SpellCasting" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, RandomFloat( 0.5, 2 ) )
	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorDefendMaster, BehaviorAttackAncient, BehaviorShield, BehaviorLinkens, BehaviorChrono, BehaviorKineticField } )

	thisEntity.LastMasterOrigin = -1
	thisEntity.NextRefresh = -1

	local allFriends = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC, 0, 0, false )

	for _,friend in pairs(allFriends) do
		if not friend:IsNull() and friend:IsAlive() and friend:GetUnitName() == "npc_dota_creature_primordial_lifeform" then
			thisEntity.Master = friend
			break
		end
	end
	if thisEntity.Master then
		RefreshMasterOrigin()
		thisEntity.NextRefresh = GameRules:GetGameTime() + 5
	end
end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsControllableByAnyPlayer() or GameRules.GameIsFinished then
		return nil
	end
	return behaviorSystem:Think()
end

function RefreshMasterOrigin()
	thisEntity.LastMasterOrigin = thisEntity.Master:GetAbsOrigin() + RandomVector(300)
	thisEntity.NextRefresh = GameRules:GetGameTime() + 8
end

--------------------------------------------------------------------------------------------------------

BehaviorDefendMaster = {}

function BehaviorDefendMaster:Evaluate()
	desire = 0
	if thisEntity.Master and not thisEntity.Master:IsNull() and thisEntity.Master:IsAlive() then
		desire = 1
		if GameRules:GetGameTime() >= thisEntity.NextRefresh then
			RefreshMasterOrigin()
		end
	end

	return desire
end

function BehaviorDefendMaster:Begin()
	local orders =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
			Position = thisEntity.LastMasterOrigin
		}
	return orders
end

BehaviorDefendMaster.Continue = BehaviorDefendMaster.Begin

--------------------------------------------------------------------------------------------------------

BehaviorAttackAncient = {}

function BehaviorAttackAncient:Evaluate()
	desire = 0
	if not thisEntity.Master or thisEntity.Master:IsNull() or not thisEntity.Master:IsAlive() then
		desire = 1
	end

	return desire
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

BehaviorLinkens = {}

function BehaviorLinkens:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_sphere" then
			self.LinkensAbility = item
		end
	end
	if self.LinkensAbility and self.LinkensAbility:IsFullyCastable() and thisEntity.Master and thisEntity.Master:IsAlive() then
		if not thisEntity.Master:HasModifier("modifier_temple_guardian_immunity") then
			desire = 4
		end
	end
	

	return desire
end

function BehaviorLinkens:Begin()
	if self.LinkensAbility and self.LinkensAbility:IsFullyCastable() and thisEntity.Master:IsAlive() then
		if not thisEntity.Master:HasModifier("modifier_temple_guardian_immunity") then
			local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.LinkensAbility:entindex(),
				TargetIndex = thisEntity.Master:entindex(),
			}
			return order
		end
	end

	return nil
end

BehaviorLinkens.Continue = BehaviorLinkens.Begin

--------------------------------------------------------------------------------------------------------

BehaviorShield = {}

function BehaviorShield:Evaluate()
	local desire = 0

	self.shieldAbility = thisEntity:FindAbilityByName( "balance_keeper_shield" )
	if self.shieldAbility and self.shieldAbility:IsFullyCastable() and thisEntity.Master and thisEntity.Master:IsAlive() then
		if thisEntity.Master:IsAlive() and not thisEntity.Master:HasModifier("modifier_balance_keeper_shield") and not thisEntity.Master:HasModifier("modifier_temple_guardian_immunity") then
			desire = 5
		end
	end

	return desire
end

function BehaviorShield:Begin()
	if self.shieldAbility and self.shieldAbility:IsFullyCastable() and thisEntity.Master:IsAlive() then
		if not thisEntity.Master:HasModifier("modifier_balance_keeper_shield") and not thisEntity.Master:HasModifier("modifier_temple_guardian_immunity") then
			local order =
				{
					UnitIndex = thisEntity:entindex(),
					OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
					AbilityIndex = self.shieldAbility:entindex(),
					Position = thisEntity.Master:GetOrigin(),
				}
			return order
		end
	end

	return nil
end

BehaviorShield.Continue = BehaviorShield.Begin

--------------------------------------------------------------------------------------------------------

BehaviorChrono = {}

function BehaviorChrono:Evaluate()
	local desire = 0

	self.chronoAbility = thisEntity:FindAbilityByName( "sentinel_sphere" )
	if self.chronoAbility and self.chronoAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*3 + 1
		end
	end

	return desire
end

function BehaviorChrono:Begin()
	if self.chronoAbility and self.chronoAbility:IsFullyCastable() then
		local hTarget = HordeAICore:RandomEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		if not hTarget:HasModifier("modifier_faceless_void_chronosphere_freeze") then
			local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
				AbilityIndex = self.chronoAbility:entindex(),
				Position = hTarget:GetOrigin(),
			}
			Timers:CreateTimer(3.5, function() 
				thisEntity.AllowFields = true 
			end)
			return order
		end
	end

	return nil
end

BehaviorChrono.Continue = BehaviorChrono.Begin

--------------------------------------------------------------------------------------------------------

BehaviorKineticField = {}

function BehaviorKineticField:Evaluate()
	local desire = 0
	if thisEntity.AllowFields ~= true then return desire end

	self.kineticFieldAbility = thisEntity:FindAbilityByName( "disruptor_kinetic_field" )
	if self.kineticFieldAbility and self.kineticFieldAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*3 + 1
		end
	end

	return desire
end

function BehaviorKineticField:Begin()
	if self.kineticFieldAbility and self.kineticFieldAbility:IsFullyCastable() then
		local hTarget = HordeAICore:RandomEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
			AbilityIndex = self.kineticFieldAbility:entindex(),
			Position = hTarget:GetOrigin(),
		}
		return order
	end

	return nil
end

BehaviorKineticField.Continue = BehaviorKineticField.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorDefendMaster, BehaviorAttackAncient, BehaviorShield, BehaviorLinkens, BehaviorChrono, BehaviorKineticField }