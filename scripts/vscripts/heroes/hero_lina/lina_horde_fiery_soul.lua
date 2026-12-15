LinkLuaModifier("modifier_lina_horde_fiery_soul", 	"heroes/hero_lina/lina_horde_fiery_soul", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lina_horde_crit_debuff", 	"heroes/hero_lina/lina_horde_fiery_soul", LUA_MODIFIER_MOTION_NONE)


--------------------------------------------------------------------------------

lina_horde_fiery_soul = class({})

--------------------------------------------------------------------------------

function lina_horde_fiery_soul:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_fiery_soul.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_jakiro/jakiro_liquid_fire_debuff.vpcf", context)
end

--------------------------------------------------------------------------------

function lina_horde_fiery_soul:GetIntrinsicModifierName()
	return "modifier_lina_horde_fiery_soul"
end

--------------------------------------------------------------------------------

function lina_horde_fiery_soul:OnAbilityUpgrade(hUpgradeAbility)
	if hUpgradeAbility:GetName() == "special_bonus_unique_lina_4" then
		self:GetCaster():FindModifierByName("modifier_lina_horde_fiery_soul"):ForceRefresh()
	end
end

--------------------------------------------------------------------------------

function lina_horde_fiery_soul:CriticalMark(hTarget)
	local hCaster = self:GetCaster()
	if not hCaster:HasTalent("special_bonus_unique_lina_crit_debuff") then return end
	hTarget:AddNewModifier(hCaster, self, "modifier_lina_horde_crit_debuff", {duration = self:GetSpecialValueFor("target_crit_debuff_duration")})
end

--------------------------------------------------------------------------------

modifier_lina_horde_fiery_soul = class({})

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:IsPurgable() 		return false end
function modifier_lina_horde_fiery_soul:DestroyOnExpire()	return false end
function modifier_lina_horde_fiery_soul:IsHidden()			return self:GetStackCount() == 0 end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nAttackSpeed = hAbility:GetSpecialValueFor("fiery_soul_attack_speed_bonus")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("fiery_soul_move_speed_bonus")
	self.nMagicResistPerStack = hAbility:GetSpecialValueFor("fiery_soul_magic_resist")
	self.nDuration = hAbility:GetSpecialValueFor("fiery_soul_stack_duration")
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:OnRefresh(kv)
	self:OnCreated(kv)
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:OnIntervalThink()
	self:SetStackCount(0)
	self:StartIntervalThink(-1)
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:OnTakeDamage(event)
	if not IsServer() then return end
	local hAttacker = event.attacker
	local hTarget = event.unit
	local hInflictor = event.inflictor
	local hAbility = self:GetAbility()
	
	if hAttacker ~= self:GetParent() or not hAbility or not hInflictor or hInflictor:IsItem() then return end

	if bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_NO_DIRECTOR_EVENT) == DOTA_DAMAGE_FLAG_NO_DIRECTOR_EVENT then return end

	if self:GetStackCount() < hAbility:GetSpecialValueFor("fiery_soul_max_stacks") then
		self:IncrementStackCount()
	end

	self:SetDuration(self.nDuration, true)
	self:StartIntervalThink(self.nDuration)
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:GetModifierMagicalResistanceBonus()
	return self.nMagicResistPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_lina_horde_fiery_soul:OnAbilityFullyCast(event)
	if not IsServer() then return end

	local hUnit = event.unit
	local sAbilityName = event.ability:GetName()

	if not hUnit or hUnit ~= self:GetParent() or sAbilityName ~= "lina_flame_cloak" then
		return 0
	end

	self:SetStackCount(self:GetAbility():GetSpecialValueFor("fiery_soul_max_stacks"))

	self:SetDuration(self.nDuration, true)
	self:StartIntervalThink(self.nDuration)
end

--------------------------------------------------------------------------------

modifier_lina_horde_crit_debuff = class({})

--------------------------------------------------------------------------------

function modifier_lina_horde_crit_debuff:OnCreated()
	self.nCritMult = self:GetAbility():GetSpecialValueFor("target_crit_multiplier")
end

--------------------------------------------------------------------------------

function modifier_lina_horde_crit_debuff:DeclareFunctions()
	return {MODIFIER_PROPERTY_PREATTACK_TARGET_CRITICALSTRIKE}
end

--------------------------------------------------------------------------------

function modifier_lina_horde_crit_debuff:GetModifierPreAttack_Target_CriticalStrike(event)
	return event.attacker == self:GetCaster() and self.nCritMult or 0
end