spectre_horde_haunt_single = class({})

---------------------------------------------------------------------------------------------------------

LinkLuaModifier("modifier_spectre_horde_haunt_single", "heroes/hero_spectre/spectre_horde_haunt_single", LUA_MODIFIER_MOTION_NONE)

---------------------------------------------------------------------------------------------------------

function spectre_horde_haunt_single:OnSpellStart()
	local target = self:GetCursorTarget()
	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("duration")
	local illusion_damage_outgoing = self:GetSpecialValueFor("tooltip_outgoing")
	local illusion_damage_incoming = self:GetSpecialValueFor("tooltip_illusion_total_damage_incoming")

	if target:TriggerSpellAbsorb(self) then return 0 end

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

	local illus = CreateIllusions(caster, caster, modifierParams, 1, 0, false, true)
	illus[1]:SetOrigin(target:GetOrigin()+RandomVector(58))
	illus[1]:AddNewModifier(caster, self, "modifier_spectre_haunt", {})

	EmitSoundOn("Hero_Spectre.Haunt", illus[1])

	ExecuteOrderFromTable({
		OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
		UnitIndex = illus[1]:entindex(),
		Position = target:GetOrigin()
	})

	if caster:GetName() == "npc_dota_hero_spectre" then
		EmitSoundOnEntityForPlayer("HordeSpectre.HauntCast", caster, caster:GetPlayerOwnerID())
	end
end