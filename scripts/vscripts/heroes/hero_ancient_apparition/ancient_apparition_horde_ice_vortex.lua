LinkLuaModifier("modifier_ancient_apparition_horde_ice_vortex_thinker", 	"heroes/hero_ancient_apparition/ancient_apparition_horde_ice_vortex", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_horde_ice_vortex", 								"heroes/hero_ancient_apparition/ancient_apparition_horde_ice_vortex", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------

ancient_apparition_horde_ice_vortex = class({})

------------------------------------------------------------------------------------------

function ancient_apparition_horde_ice_vortex:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_ancient_apparition/ancient_ice_vortex.vpcf", context)
	PrecacheResource("particle", "particles/generic_gameplay/generic_slowed_cold.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_frost.vpcf", context)
end

------------------------------------------------------------------------------------------

function ancient_apparition_horde_ice_vortex:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

------------------------------------------------------------------------------------------

function ancient_apparition_horde_ice_vortex:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = GetGroundPosition(self:GetCursorPosition(), nil)

	CreateModifierThinker(hCaster, self, "modifier_ancient_apparition_horde_ice_vortex_thinker", {duration = self:GetSpecialValueFor("vortex_duration")}, vPosition, hCaster:GetTeam(), false)
	AddFOWViewer(hCaster:GetTeam(), vPosition, self:GetSpecialValueFor("radius"), self:GetSpecialValueFor("vortex_duration"), false)

	EmitSoundOnLocationWithCaster(vPosition, "Hero_Ancient_Apparition.IceVortex", hCaster)
	hCaster:EmitSound("Hero_Ancient_Apparition.IceVortexCast")
end

------------------------------------------------------------------------------------------

modifier_ancient_apparition_horde_ice_vortex_thinker = class({})

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_ice_vortex_thinker:IsPurgable()			return false end
function modifier_ancient_apparition_horde_ice_vortex_thinker:IsAura() 				return true end
function modifier_ancient_apparition_horde_ice_vortex_thinker:GetAuraRadius()		return self.nRadius end
function modifier_ancient_apparition_horde_ice_vortex_thinker:GetAuraSearchTeam()	return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_ancient_apparition_horde_ice_vortex_thinker:GetAuraSearchType()	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_ancient_apparition_horde_ice_vortex_thinker:GetModifierAura()		return "modifier_horde_ice_vortex" end

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_ice_vortex_thinker:OnCreated()
	if IsClient() then return end
	self.nRadius = self:GetAbility():GetSpecialValueFor("radius")

	local nVortexFX = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_ice_vortex.vpcf", PATTACH_CUSTOMORIGIN, self:GetCaster())
	ParticleManager:SetParticleControlEnt(nVortexFX, 0, self:GetParent(), PATTACH_OVERHEAD_FOLLOW, nil, Vector(0, 0, 0), true)
	ParticleManager:SetParticleControl(nVortexFX, 5, Vector(self.nRadius, self.nRadius, self.nRadius))
	self:AddParticle(nVortexFX, false, false, -1, false, true)

	self:GetParent():EmitSound("Hero_Ancient_Apparition.IceVortex.lp")
end

------------------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_ice_vortex_thinker:OnDestroy()
	if IsClient() then return end
	self:GetParent():StopSound("Hero_Ancient_Apparition.IceVortex.lp")
end

------------------------------------------------------------------------------------------

modifier_horde_ice_vortex = class({})

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()

	self.nMoveSlow = hAbility:GetSpecialValueFor("movement_speed_pct")
	self.nMagicResist = hAbility:GetSpecialValueFor("spell_resist_pct")

	if IsClient() then return end
	self:StartIntervalThink(1)

	self.hInnate = hCaster:FindAbilityByName("ancient_apparition_horde_bone_chill")
	self.tDamageTable = {
		attacker = hCaster,
		victim = self:GetParent(),
		damage = hAbility:GetSpecialValueFor("damage_per_second"),
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = hAbility
	}
end

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:OnIntervalThink()
	ApplyDamage(self.tDamageTable)
	if self.hInnate then self.hInnate:BoneChill(self:GetParent()) end
end

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:GetModifierMagicalResistanceBonus()
	return self.nMagicResist
end

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow
end

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:GetEffectName()
	return "particles/generic_gameplay/generic_slowed_cold.vpcf"
end

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:GetStatusEffectName()
	return "particles/status_fx/status_effect_frost.vpcf"
end

------------------------------------------------------------------------------------------

function modifier_horde_ice_vortex:StatusEffectPriority()
	return MODIFIER_PRIORITY_HIGH
end