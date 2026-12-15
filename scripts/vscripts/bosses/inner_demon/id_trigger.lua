function OnEnteredPit(trigger)
	caster = trigger.activator
	if not caster:IsHero() and not caster:IsOwnedByAnyPlayer() then return end
	local ID = FindUnitsInRadius( caster:GetTeam(), caster:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, 0, 0, false )
	if #ID > 0 then
		for _,enemy in pairs(ID) do
			if enemy:GetUnitName() == "npc_dota_creature_map_boss_2" then
				EmitSoundOnLocationForPlayer( "ID_Pit", enemy:GetAbsOrigin(), caster:GetPlayerOwnerID() )
			end
		end
	end
end
