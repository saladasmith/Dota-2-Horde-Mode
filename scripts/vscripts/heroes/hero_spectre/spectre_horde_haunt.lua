spectre_horde_haunt = class({})

---------------------------------------------------------------------------------------------------------

function spectre_horde_haunt:Precache( context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_spectre.vsndevts", context)
end

---------------------------------------------------------------------------------------------------------

function spectre_horde_haunt:OnSpellStart()
	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("duration")
	local illusion_damage_outgoing = self:GetSpecialValueFor("tooltip_outgoing")
	local illusion_damage_incoming = self:GetSpecialValueFor("tooltip_illusion_total_damage_incoming")
	local minimum_towers = self:GetSpecialValueFor("minimum_towers")
	local current_towers = 0
	local fort = nil

	local modifierParams = {
		outgoing_damage = illusion_damage_outgoing - 100,
		incoming_damage = illusion_damage_incoming - 100,
		bounty_base = 0,
        bounty_growth = 0,
        outgoing_damage_structure = illusion_damage_outgoing - 100,
        outgoing_damage_roshan = illusion_damage_outgoing - 100,
        duration = duration
	}

	EmitSoundOn("Hero_Spectre.HauntCast", caster)

	local heroes = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, FIND_ANY_ORDER, false)
	for _, hero in pairs(heroes) do
		if hero:IsRealHero() and not hero:IsClone() and not hero:IsCommandRestricted() and not hero:IsTempestDouble() and hero ~= caster then
			local illus = CreateIllusions(caster, caster, modifierParams, 1, 0, false, true)
			illus[1]:SetOrigin(hero:GetOrigin()+RandomVector(58))
			illus[1]:AddNewModifier(caster, self, "modifier_spectre_haunt", {})
			EmitSoundOn("Hero_Spectre.Haunt", illus[1])
			ExecuteOrderFromTable({
				OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
				UnitIndex = illus[1]:entindex(),
				Position = hero:GetOrigin()
			})
		end
	end

	local buildings = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
	for _, building in pairs(buildings) do
		if building:IsTower() and not building:IsInvulnerable() then
			local illus = CreateIllusions(caster, caster, modifierParams, 1, caster:GetHullRadius(), false, true)
			illus[1]:SetOrigin(building:GetOrigin()+RandomVector(58))
			illus[1]:AddNewModifier(caster, self, "modifier_spectre_haunt", {})
			EmitSoundOn("Hero_Spectre.Haunt", illus[1])
			ExecuteOrderFromTable({
				OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
				UnitIndex = illus[1]:entindex(),
				Position = building:GetOrigin()
			})
			current_towers = current_towers + 1
		elseif building:GetName() == "dota_defenders_fort" then
			fort = building
			local illus = CreateIllusions(caster, caster, modifierParams, 1, caster:GetHullRadius(), false, true)
			illus[1]:SetOrigin(fort:GetOrigin()+Vector(300,300,0))
			illus[1]:AddNewModifier(caster, self, "modifier_spectre_haunt", {})
			EmitSoundOn("Hero_Spectre.Haunt", illus[1])
			ExecuteOrderFromTable({
				OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
				UnitIndex = illus[1]:entindex(),
				Position = fort:GetOrigin()
			})
		end
	end
	while current_towers < minimum_towers do
		local illus = CreateIllusions(caster, caster, modifierParams, 1, caster:GetHullRadius(), false, true)
		illus[1]:SetOrigin(fort:GetOrigin()+Vector(300,300)+RandomVector(100))
		illus[1]:AddNewModifier(caster, self, "modifier_spectre_haunt", {})
		EmitSoundOn("Hero_Spectre.Haunt", illus[1])
		ExecuteOrderFromTable({
			OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
			UnitIndex = illus[1]:entindex(),
			Position = fort:GetOrigin()
		})
		current_towers = current_towers + 1
	end

	if caster:GetName() == "npc_dota_hero_spectre" then
		EmitSoundOnEntityForPlayer("HordeSpectre.HauntCast", caster, caster:GetPlayerOwnerID())
	end
end