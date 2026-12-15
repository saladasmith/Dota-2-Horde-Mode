LinkLuaModifier("modifier_undead_bandit_snatch", 		"heroes/hero_undead_bandit/undead_bandit_snatch", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undead_bandit_snatch_active",	"heroes/hero_undead_bandit/undead_bandit_snatch", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

undead_bandit_snatch = class({})

--------------------------------------------------------------------------------

function undead_bandit_snatch:Precache( context )
	--PrecacheResource("particle", "", context)
end

--------------------------------------------------------------------------------

function undead_bandit_snatch:OnSpellStart()
	local hCaster = self:GetCaster()
	
	hCaster:AddNewModifier(hCaster, self, "modifier_undead_bandit_snatch", {duration = self:GetSpecialValueFor("duration")})
	hCaster:AddNewModifier(hCaster, self, "modifier_undead_bandit_snatch_active", {duration = self:GetSpecialValueFor("active_duration")})

	EmitSoundOn("UndeadBandit.Snatch.Cast", hCaster)
end

--------------------------------------------------------------------------------

modifier_undead_bandit_snatch = class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nDamagePerStack = hAbility:GetSpecialValueFor("dmg_per_stack")
	self.nAttackSpeedPerStack = hAbility:GetSpecialValueFor("attack_speed_per_stack")
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.nDamagePerStack = hAbility:GetSpecialValueFor("dmg_per_stack")
	self.nAttackSpeedPerStack = hAbility:GetSpecialValueFor("attack_speed_per_stack")
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:GetModifierPreAttack_BonusDamage()
	return self.nDamagePerStack * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeedPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:GetEffectName()
	return "particles/units/heroes/undead_bandit/undead_bandit_snatch.vpcf"
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------

modifier_undead_bandit_snatch_active = class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch_active:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch_active:OnCreated(kv)
	self.nBossMultiplier = self:GetAbility():GetSpecialValueFor("boss_multiplier")
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch_active:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_snatch_active:OnAttackLanded(event)
	if not IsServer() or (event.attacker ~= self:GetParent() and event.target ~= self:GetParent()) then return end

	local hModifier = self:GetParent():FindModifierByName("modifier_undead_bandit_snatch")
	if not hModifier then return end
	
	local hUnit = event.attacker == self:GetParent() and event.target or event.attacker

	if hUnit:IsHero() or hUnit:IsConsideredHero() then
		hModifier:SetStackCount(hModifier:GetStackCount() + self.nBossMultiplier)
	else
		hModifier:IncrementStackCount()
	end
end