function Spawn( entityKeyValues )
	if not IsServer() then
		return
	end

	if thisEntity == nil then
		return
	end

	local flDelay = RandomFloat( 0.5, 1 )

	thisEntity.hShield = thisEntity:FindAbilityByName( "balance_keeper_shield" )
	thisEntity.flShieldSearchRadius = thisEntity.hShield:GetCastRange( thisEntity:GetOrigin(), nil )

	thisEntity.hSphere = thisEntity:FindItemInInventory( "item_sphere" )
	thisEntity.flSphereSearchRadius = thisEntity.hSphere:GetCastRange( thisEntity:GetOrigin(), nil )


	thisEntity:SetContextThink("BalanceKeeperThink", BalanceKeeperThink, flDelay)
end

function BalanceKeeperThink()
	if thisEntity == nil or thisEntity:IsNull() or thisEntity:IsAlive() == false or thisEntity:IsControllableByAnyPlayer() or GameRules.GameIsFinished then
		return -1
	end

	if GameRules:IsGamePaused() == true then
		return 1.5
	end

	if thisEntity.hShield ~= nil and thisEntity.hShield:IsFullyCastable() then
		local hEnemies = FindUnitsInRadius( thisEntity:GetTeamNumber(), thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false )
		if #hEnemies == 0 then
			return AutoAttackBehavior()
		else
			return CastShield()
		end
	end

	if thisEntity.hSphere ~= nil and thisEntity.hSphere:IsFullyCastable() then
		local hEnemies = FindUnitsInRadius( thisEntity:GetTeamNumber(), thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false )
		if #hEnemies == 0 then
			return AutoAttackBehavior()
		else
			return CastSphere()
		end
	end

	return AutoAttackBehavior()
end

function CastShield()
	local hTarget = WeakestAllyInRangeWithoutModifier( thisEntity, thisEntity.flShieldSearchRadius, "modifier_balance_keeper_shield" )
	if hTarget == nil then
		return AutoAttackBehavior()
	end

	ExecuteOrderFromTable({
		UnitIndex = thisEntity:entindex(),
		OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
		AbilityIndex = thisEntity.hShield:entindex(),
		Position = hTarget:GetAbsOrigin(),
		Queue = false,
	})

	return 1.5
end

function CastSphere()
	local hTarget = WeakestActualAllyHeroInRange( thisEntity, thisEntity.flShieldSearchRadius )
	if hTarget == nil then
		return AutoAttackBehavior()
	end

	ExecuteOrderFromTable({
		UnitIndex = thisEntity:entindex(),
		OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
		AbilityIndex = thisEntity.hSphere:entindex(),
		TargetIndex = hTarget:entindex(),
		Queue = false,
	})

	return 1.5
end

function AutoAttackBehavior()
	if thisEntity:GetAggroTarget() == nil then
		local hAncient = Entities:FindByName(nil, "dota_defenders_fort")

		if not hAncient then
			return -1
		end

		if hAncient:IsInvulnerable() then
			return DestroyTowers()
		end

		return DestroyAncient()
	end

	return 2.5
end

function DestroyTowers()
	local RadiantBuildings = FindUnitsInRadius(DOTA_TEAM_BADGUYS, thisEntity:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	for _, Building in pairs(RadiantBuildings) do
		if Building:IsTower() and not Building:IsInvulnerable() then
			ExecuteOrderFromTable({
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
				Position = Building:GetAbsOrigin(),
				Queue = false,
			})
			return 3.0
		end
	end

	return 1.5
end

function DestroyAncient()
	local hAncient = Entities:FindByName(nil, "dota_defenders_fort")

	if not hAncient then
		thisEntity:Stop()
		return -1
	end

	ExecuteOrderFromTable({
		UnitIndex = thisEntity:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
		Position = hAncient:GetAbsOrigin(),
		Queue = false,
	})

	return 3.5
end
