function WeakestUnshieldedAllyHeroInRange( entity, range )
	local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, entity:GetOrigin(), entity, range, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, 0, 0, false )

	local minHP = nil
	local target = nil

	for _,enemy in pairs(enemies) do
		local distanceToEnemy = (entity:GetOrigin() - enemy:GetOrigin()):Length()
		local HP = enemy:GetHealth()
		if enemy:IsAlive() and (minHP == nil or HP < minHP) and distanceToEnemy < range and not enemy:HasModifier("modifier_balance_keeper_shield") then
			minHP = HP
			target = enemy
		end
	end

	return target
end

function StrongestEnemyHeroInRange( entity, range )
	local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, entity:GetOrigin(), entity, range, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO + DOTA_UNIT_TARGET_FLAG_NOT_SUMMONED, 0, false )

	local maxDMG = nil
	local target = nil

	for _,enemy in pairs(enemies) do
		local distanceToEnemy = (entity:GetOrigin() - enemy:GetOrigin()):Length()
		local DMG = enemy:GetAverageTrueAttackDamage(enemy)
		if enemy:IsAlive() and enemy:IsRealHero() and (maxDMG == nil or DMG > maxDMG) and distanceToEnemy < range then
			maxDMG = DMG
			target = enemy
		end
	end

	return target
end



function WeakestAllyInRangeWithoutModifier( hEntity, flRange, sModifier)
	local hAllies = FindUnitsInRadius( hEntity:GetTeamNumber(), hEntity:GetOrigin(), nil, flRange, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )

	local minHP = nil
	local hTarget = nil

	for _, hAlly in pairs(hAllies) do
		local HP = hAlly:GetHealth()
		if hAlly:IsAlive() and (minHP == nil or HP < minHP) and not hAlly:HasModifier(sModifier) then
			minHP = HP
			hTarget = hAlly
		end
	end

	return hTarget
end


function WeakestActualAllyHeroInRange( hEntity, flRange)
	local hAllies = FindUnitsInRadius( hEntity:GetTeamNumber(), hEntity:GetOrigin(), nil, flRange, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, 0, 0, false )

	local minHP = nil
	local hTarget = nil

	for _, hAlly in pairs(hAllies) do
		local HP = hAlly:GetHealth()
		if hAlly ~= hEntity and hAlly:IsAlive() and (minHP == nil or HP < minHP) and not hAlly:HasModifier("modifier_balance_keeper_shield") then
			minHP = HP
			hTarget = hAlly
		end
	end

	return hTarget
end