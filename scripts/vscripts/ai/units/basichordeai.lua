function Spawn( entityKeyValues )
	if not IsServer() then
		return
	end

	if thisEntity == nil then
		return
	end

	if sBossNameList[thisEntity:GetUnitName()] == true then
		thisEntity.GoMidLane = true
	end

	thisEntity:SetContextThink("BasicThink", BasicThink, 0.5)
end

function BasicThink()
	if thisEntity == nil or thisEntity:IsNull() or thisEntity:IsAlive() == false or thisEntity:IsControllableByAnyPlayer() or GameRules.GameIsFinished then
		return -1
	end

	if GameRules:IsGamePaused() == true then
		return 1
	end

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

	return 1
end

function DestroyTowers()
	local RadiantBuildings = FindUnitsInRadius(DOTA_TEAM_BADGUYS, thisEntity:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	for _, Building in pairs(RadiantBuildings) do
		if (Building:IsTower() and not Building:IsInvulnerable()) and (thisEntity.GoMidLane ~= true or sBossMidLaneTowers[Building:GetName()] == true) then
			ExecuteOrderFromTable({
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
				Position = Building:GetAbsOrigin(),
				Queue = false,
			})
			return 5.0
		end
	end

	return 5.0
end

function DestroyAncient()
	local hAncient = Entities:FindByName(nil, "dota_defenders_fort")

	if not hAncient then
		return -1
	end

	ExecuteOrderFromTable({
		UnitIndex = thisEntity:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
		Position = hAncient:GetAbsOrigin(),
		Queue = false,
	})

	return 5.0
end
