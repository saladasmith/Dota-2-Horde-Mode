LinkLuaModifier("modifier_bane_horde_brain_sap_effect", "heroes/hero_bane/bane_horde_brain_sap", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------------------------

bane_horde_brain_sap = class({})

------------------------------------------------------------------------------------------------------------

function bane_horde_brain_sap:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_bane/bane_enfeeble.vpcf", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_bane.vsndevts", context )
end

------------------------------------------------------------------------------------------------------------

function bane_horde_brain_sap:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

------------------------------------------------------------------------------------------------------------

function bane_horde_brain_sap:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local brain_sap_damage = self:GetSpecialValueFor("brain_sap_damage")
	local secondary_heal = brain_sap_damage * self:GetSpecialValueFor("secondary_target_heal_pct") / 100
	local radius = self:GetSpecialValueFor("radius")

	local damageTable = {
		victim = nil,
		attacker = caster,
		damage = brain_sap_damage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	EmitSoundOn("Hero_Bane.BrainSap", caster)

	caster:HealWithParams(brain_sap_damage, self, false, true, caster, false)

	local units = FindUnitsInRadius(caster:GetTeamNumber(), target:GetAbsOrigin(), target, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, unit in pairs(units) do
		damageTable.victim = unit
		ApplyDamage(damageTable)

		caster:HealWithParams(secondary_heal, self, false, true, caster, false)
		
		local brainSapFx = ParticleManager:CreateParticle("particles/units/heroes/hero_bane/bane_sap.vpcf", PATTACH_ABSORIGIN, caster)
		ParticleManager:SetParticleControlEnt(brainSapFx, 0, caster, PATTACH_POINT_FOLLOW, "attach_ability1", caster:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(brainSapFx, 1, unit, PATTACH_POINT_FOLLOW, "attach_hitloc", unit:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(brainSapFx)
		EmitSoundOn("Hero_Bane.BrainSap.Target", unit)
	end

	if caster:GetName() == "npc_dota_hero_bane" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeBane.BrainSapCast", caster, caster:GetPlayerOwnerID())
	end
end