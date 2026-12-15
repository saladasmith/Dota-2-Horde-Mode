LinkLuaModifier("modifier_lina_horde_slow_burn", 	"heroes/hero_lina/lina_horde_slow_burn", LUA_MODIFIER_MOTION_NONE)

if lina_horde_slow_burn == nil then
	lina_horde_slow_burn = class({})
end

---------------------------------------------------------------------

--------------------------------------------------------------------------------

modifier_lina_horde_slow_burn = class({})

--------------------------------------------------------------------------------

function modifier_lina_horde_slow_burn:OnCreated(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()
	self.nDPS = (kv.damage * hAbility:GetSpecialValueFor("burn_damage_pct") / 100) / self:GetDuration()


	self.tDamageTable = {
		attacker = self:GetCaster(),
		victim = self:GetParent(),
		damage = self.nDPS,
		damage_type = hAbility:GetAbilityDamageType(),
		damage_flags = DOTA_DAMAGE_FLAG_NO_DIRECTOR_EVENT,
		ability = hAbility
	}

	self:StartIntervalThink(1)
end

--------------------------------------------------------------------------------

function modifier_lina_horde_slow_burn:OnIntervalThink()
	ApplyDamage(self.tDamageTable)
end

--------------------------------------------------------------------------------

function modifier_lina_horde_slow_burn:GetEffectName()
	return "particles/units/heroes/hero_jakiro/jakiro_liquid_fire_debuff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_lina_horde_slow_burn:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end