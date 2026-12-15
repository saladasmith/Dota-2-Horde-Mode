LinkLuaModifier("modifier_bane_horde_enfeeble_effect", "heroes/hero_bane/bane_horde_enfeeble", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

bane_horde_enfeeble = class({})

--------------------------------------------------------------------------------

function bane_horde_enfeeble:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_bane/bane_enfeeble.vpcf", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_bane.vsndevts", context )
end

--------------------------------------------------------------------------------

function bane_horde_enfeeble:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function bane_horde_enfeeble:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local duration = self:GetSpecialValueFor("duration")
	local radius = self:GetSpecialValueFor("radius")

	EmitSoundOn("Hero_Bane.Enfeeble.Cast", caster)

	local units = FindUnitsInRadius(caster:GetTeamNumber(), target:GetAbsOrigin(), target, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, unit in pairs(units) do
		unit:AddNewModifier(caster, self, "modifier_bane_horde_enfeeble_effect", {duration = duration * (1 - unit:GetStatusResistance())})
		EmitSoundOn("Hero_Bane.Enfeeble", unit)
	end

	if caster:GetName() == "npc_dota_hero_bane" then
		EmitSoundOnEntityForPlayer("HordeBane.EnfeebleCast", caster, caster:GetPlayerOwnerID())
	end
end

------------------------------------------------------------------------------------------------------------------------------------------------
if modifier_bane_horde_enfeeble_effect == nil then modifier_bane_horde_enfeeble_effect = class({}) end

--------------------------------------------------------------------------------

function modifier_bane_horde_enfeeble_effect:OnCreated(params)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	
	self.nDamageReduction = -hAbility:GetSpecialValueFor("damage_reduction")
	self.nCastTimeReduction = -hAbility:GetSpecialValueFor("cast_reduction")
	self.nDPS = hAbility:GetSpecialValueFor("enfeeble_tick_damage")

	if not IsServer() then return end

	self.tDamageTable = {
		attacker = self:GetCaster(),
		victim = self:GetParent(),
		damage = self.nDPS,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	self:StartIntervalThink(1)
	self:OnIntervalThink()
end

function modifier_bane_horde_enfeeble_effect:OnIntervalThink()
	ApplyDamage(self.tDamageTable)
end

--------------------------------------------------------------------------------

function modifier_bane_horde_enfeeble_effect:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_bane_horde_enfeeble_effect:GetModifierDamageOutgoing_Percentage(params)
	return self.nDamageReduction
end

--------------------------------------------------------------------------------

function modifier_bane_horde_enfeeble_effect:GetModifierPercentageCasttime()
    return self.nCastTimeReduction
end

--------------------------------------------------------------------------------

function modifier_bane_horde_enfeeble_effect:OnTooltip()
    return self.nDPS
end

--------------------------------------------------------------------------------

function modifier_bane_horde_enfeeble_effect:GetEffectName()
	return "particles/units/heroes/hero_bane/bane_enfeeble.vpcf"
end

--------------------------------------------------------------------------------

function modifier_bane_horde_enfeeble_effect:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end