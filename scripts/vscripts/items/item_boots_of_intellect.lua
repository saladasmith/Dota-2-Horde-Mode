-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_boots_of_intellect == nil then item_boots_of_intellect = class({}) end

--------------------------------------------------------------------------------

LinkLuaModifier( "modifier_item_boots_of_intellect", 					"items/item_boots_of_intellect.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_boots_of_intellect_active_aura", 		"items/item_boots_of_intellect.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_boots_of_intellect_active_aura_debuff", "items/item_boots_of_intellect.lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function item_boots_of_intellect:GetIntrinsicModifierName()
	return "modifier_item_boots_of_intellect" 
end

--------------------------------------------------------------------------------

function item_boots_of_intellect:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("active_radius")
end

--------------------------------------------------------------------------------

function item_boots_of_intellect:OnSpellStart()
	local duration = self:GetSpecialValueFor("active_duration")
	local caster = self:GetCaster()
	caster:AddNewModifier(caster, self, "modifier_item_boots_of_intellect_active_aura", {duration = duration})
	EmitSoundOn("IntellectBoots.Active", caster)
end

--------------------------------------------------------------------------------

if modifier_item_boots_of_intellect == nil then modifier_item_boots_of_intellect = class({}) end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:IsHidden()		return true end
function modifier_item_boots_of_intellect:IsPurgable()		return false end
function modifier_item_boots_of_intellect:RemoveOnDeath()	return false end
function modifier_item_boots_of_intellect:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:OnCreated()
	local hAbility = self:GetAbility()

	self.bonus_movement_speed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.bonus_agility = hAbility:GetSpecialValueFor("bonus_agility")
	self.bonus_strength = hAbility:GetSpecialValueFor("bonus_strength")
	self.bonus_intellect = hAbility:GetSpecialValueFor("bonus_intellect")
	self.bonus_attack_speed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.bonus_mana_regen = hAbility:GetSpecialValueFor("hAbility")
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:GetModifierConstantManaRegen()
	return self.bonus_mana_regen
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:GetModifierBonusStats_Agility()
	return self.bonus_agility
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

--------------------------------------------------------------------------------

if modifier_item_boots_of_intellect_active_aura == nil then modifier_item_boots_of_intellect_active_aura = class({}) end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura:IsHidden()		return false end
function modifier_item_boots_of_intellect_active_aura:IsPurgable()		return false end
function modifier_item_boots_of_intellect_active_aura:RemoveOnDeath()	return true end
function modifier_item_boots_of_intellect_active_aura:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nRadius = hAbility:GetSpecialValueFor("active_radius")
	self.nBonusManaRegenPct = hAbility:GetSpecialValueFor("active_max_mana_regen")
	
	if not IsServer() then return end

    local nActiveFX = ParticleManager:CreateParticle("particles/items/intellect_boots/intellect_boots.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
    ParticleManager:SetParticleControl(nActiveFX, 1, Vector(hParent:GetModelRadius(), 1, 1))
    self:AddParticle(nActiveFX, false, false, -1, false, false)

	local nRadiusFX = ParticleManager:CreateParticle("particles/items/boots_of_intellect_aoe.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControl(nRadiusFX, 1, Vector(self.nRadius, 1, 1))
	self:AddParticle(nRadiusFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura:IsAura()                      return true end
function modifier_item_boots_of_intellect_active_aura:IsAuraActiveOnDeath()         return false end
function modifier_item_boots_of_intellect_active_aura:GetAuraRadius()               return self.nRadius end
function modifier_item_boots_of_intellect_active_aura:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_item_boots_of_intellect_active_aura:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_boots_of_intellect_active_aura:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_boots_of_intellect_active_aura:GetModifierAura()             return "modifier_item_boots_of_intellect_active_aura_debuff" end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura:DeclareFunctions()
	return {MODIFIER_PROPERTY_MANA_REGEN_TOTAL_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura:GetModifierTotalPercentageManaRegen()
	return self.nBonusManaRegenPct
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura:GetTexture()
	return "item_intellect_boots"
end

--------------------------------------------------------------------------------

if modifier_item_boots_of_intellect_active_aura_debuff == nil then modifier_item_boots_of_intellect_active_aura_debuff = class({}) end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura_debuff:IsHidden()			return false end
function modifier_item_boots_of_intellect_active_aura_debuff:IsDebuff()			return true end
function modifier_item_boots_of_intellect_active_aura_debuff:IsPurgable()		return false end
function modifier_item_boots_of_intellect_active_aura_debuff:RemoveOnDeath()	return true end
function modifier_item_boots_of_intellect_active_aura_debuff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura_debuff:OnCreated()
	local hAbility = self:GetAbility()

	self.nMagicRes = -hAbility:GetSpecialValueFor("active_magic_resistance")
	self.nStatusRes = -hAbility:GetSpecialValueFor("active_stat_resist")
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING
	}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura_debuff:GetModifierMagicalResistanceBonus()
	return self.nMagicRes
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura_debuff:GetModifierStatusResistanceStacking()
	return self.nStatusRes
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura_debuff:GetTexture()
	return "item_intellect_boots"
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_intellect_active_aura_debuff:GetEffectName()
	return "particles/items/intellect_boots/intellect_boots_debuff.vpcf"
end