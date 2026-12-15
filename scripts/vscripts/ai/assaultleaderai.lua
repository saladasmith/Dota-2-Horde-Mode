require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )
	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorHypnosis, BehaviorPipe, BehaviorGreaves, BehaviorShiva, BehaviorGuard } )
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

BehaviorHypnosis = {}

function BehaviorHypnosis:Evaluate()
	local desire = 0

	-- let's not choose this twice in a row
	if behaviorSystem.currentBehavior == self then 
		return desire 
	end

	self.hypnosisAbility = thisEntity:FindAbilityByName( "assault_commander_hypnosis" )
	if self.hypnosisAbility and self.hypnosisAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*2 + 1
		end
	end

	return desire
end

function BehaviorHypnosis:Begin()
	if self.hypnosisAbility and self.hypnosisAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		if thisEntity:CanEntityBeSeenByMyTeam(hTarget) then
			local order =
				{
					UnitIndex = thisEntity:entindex(),
					OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
					AbilityIndex = self.hypnosisAbility:entindex(),
					TargetIndex = hTarget:entindex(),
					Queue = false,
				}
			return order
		end
	end

	return nil
end

BehaviorHypnosis.Continue = BehaviorHypnosis.Begin

--------------------------------------------------------------------------------------------------------

BehaviorPipe = {}

function BehaviorPipe:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_pipe" then
			self.PipeAbility = item
		end
	end
	if self.PipeAbility and self.PipeAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1200, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end
	

	return desire
end

function BehaviorPipe:Begin()
	if self.PipeAbility and self.PipeAbility:IsFullyCastable() then
		if not thisEntity:IsChanneling() then
			local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.PipeAbility:entindex(),
			}
			return order
		end
	end

	return nil
end

BehaviorPipe.Continue = BehaviorPipe.Begin

--------------------------------------------------------------------------------------------------------

BehaviorGreaves = {}

function BehaviorGreaves:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_guardian_greaves" then
			self.GreavesAbility = item
		end
	end
	if self.GreavesAbility and self.GreavesAbility:IsFullyCastable() then
		local allies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1100, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #allies >= 0 )  then
			for _,ally in pairs(allies) do
				if ally:GetHealthPercent() < 90 then
					desire = desire + 2
				end
			end
		end
	end
	

	return desire
end

function BehaviorGreaves:Begin()
	if self.GreavesAbility and self.GreavesAbility:IsFullyCastable() then
		if not thisEntity:IsChanneling() then
			local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.GreavesAbility:entindex(),
			}
			return order
		end
	end

	return nil
end

BehaviorGreaves.Continue = BehaviorGreaves.Begin

--------------------------------------------------------------------------------------------------------

BehaviorShiva = {}

function BehaviorShiva:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_shivas_guard" then
			self.ShivasAbility = item
		end
	end
	if self.ShivasAbility and self.ShivasAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 900, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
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

BehaviorGuard = {}

function BehaviorGuard:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_crimson_guard" then
			self.GuardAbility = item
		end
	end
	if self.GuardAbility and self.GuardAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1200, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies + 1
		end
	end
	

	return desire
end

function BehaviorGuard:Begin()
	if self.GuardAbility and self.GuardAbility:IsFullyCastable() then
		if not thisEntity:IsChanneling() then
			local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
				AbilityIndex = self.GuardAbility:entindex(),
			}
			return order
		end
	end

	return nil
end

BehaviorGuard.Continue = BehaviorGuard.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorHypnosis, BehaviorPipe, BehaviorGreaves, BehaviorShiva, BehaviorGuard }