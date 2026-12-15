LinkLuaModifier("modifier_merlin_mystic_field", 		"heroes/hero_merlin/merlin_mystic_field", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_merlin_mystic_field_buff", 	"heroes/hero_merlin/merlin_mystic_field", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

merlin_mystic_field = class({})

--------------------------------------------------------------------------------

function merlin_mystic_field:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/merlin/merlin_mystic_field.vpcf", context)
end

--------------------------------------------------------------------------------

function merlin_mystic_field:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function merlin_mystic_field:OnSpellStart()
	local hCaster = self:GetCaster()

	CreateModifierThinker(
		hCaster,
		self,
		"modifier_merlin_mystic_field",
		{duration = self:GetSpecialValueFor("duration")},
		self:GetCursorPosition(),
		hCaster:GetTeamNumber(),
		false
	)
end

--------------------------------------------------------------------------------

modifier_merlin_mystic_field = class({})

--------------------------------------------------------------------------------

function modifier_merlin_mystic_field:IsAura()                      return true end
function modifier_merlin_mystic_field:GetAuraRadius()               return self.nRadius end
function modifier_merlin_mystic_field:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_merlin_mystic_field:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO end
function modifier_merlin_mystic_field:GetModifierAura()             return "modifier_merlin_mystic_field_buff" end

--------------------------------------------------------------------------------

function modifier_merlin_mystic_field:OnCreated(kv)
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nRadius = hAbility:GetSpecialValueFor("radius")

	EmitSoundOn("Merlin.MysticField.Cast", hParent)
	
	local nFieldFX = ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_mystic_field.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControl(nFieldFX, 1, Vector(self.nRadius, 0, 0))
	self:AddParticle(nFieldFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_merlin_mystic_field:OnDestroy()
	if not IsServer() then return end
	local hParent = self:GetParent()

	--StopSoundOn("Merlin.PurgatoryOrb.Loop", hParent)
end

--------------------------------------------------------------------------------

modifier_merlin_mystic_field_buff = class({})

--------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nSpellAmp = hAbility:GetSpecialValueFor("bonus_spell_amp_int")
	self.nCDR = hAbility:GetSpecialValueFor("cooldown_reduction")
	self.nSpellLifesteal = hAbility:GetSpecialValueFor("spell_lifesteal") / 100
	self.bApplyPassive = hAbility:GetSpecialValueFor("apply_passive")

	if not IsServer() then return end

	local nBuffFX = ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_mystic_field_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nBuffFX, 0, hParent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nBuffFX, 1, hParent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nBuffFX, 2, hParent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	self:AddParticle(nBuffFX, true, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.nSpellAmp = hAbility:GetSpecialValueFor("bonus_spell_amp_int")
	self.nCDR = hAbility:GetSpecialValueFor("cooldown_reduction")
	self.nSpellLifesteal = hAbility:GetSpecialValueFor("spell_lifesteal") / 100
	self.bApplyPassive = hAbility:GetSpecialValueFor("apply_passive")
end

--------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

------------------------------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:GetModifierPercentageCooldown()
	return self.nCDR
end

------------------------------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:GetModifierSpellAmplify_Percentage()
	return self.nSpellAmp * self:GetParent():GetIntellect(true)
end

------------------------------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:OnTooltip()
	return self.nSpellLifesteal * 100
end

------------------------------------------------------------------------------------------------------

function modifier_merlin_mystic_field_buff:OnTakeDamage(params)
	if not IsServer() then return end
	
	local hAttacker = params.attacker
	local hTarget = params.unit
	local hAbility = params.inflictor
	local flDamage = params.damage
	local nCategory = params.damage_category
	local nFlags = params.damage_flags

	if hAttacker == nil or hAttacker ~= self:GetParent() or hAbility == nil or hTarget == nil or hAttacker == hTarget then
		return 0
	end

	if hTarget:IsBuilding() or hTarget:IsOther() then
		return 0
	end

	if bit.band(nFlags, DOTA_DAMAGE_FLAG_REFLECTION ) == DOTA_DAMAGE_FLAG_REFLECTION or bit.band(nFlags, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL ) == DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL then
		return 0
	end

	if nCategory ~= DOTA_DAMAGE_CATEGORY_SPELL then
		return 0
	end

	local flHeal = math.max(flDamage, 0) * self.nSpellLifesteal

	hAttacker:HealWithParams(flHeal, hAbility, false, true, self:GetCaster(), true)

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items3_fx/octarine_core_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
end