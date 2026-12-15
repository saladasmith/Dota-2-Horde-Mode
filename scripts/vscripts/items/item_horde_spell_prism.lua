LinkLuaModifier( "modifier_item_horde_spell_prism", 	"items/item_horde_spell_prism.lua", LUA_MODIFIER_MOTION_NONE )
-----------------------------------------------------------------------------------------------------------

if item_horde_spell_prism == nil then item_horde_spell_prism = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_horde_spell_prism:GetIntrinsicModifierName()
	return "modifier_item_horde_spell_prism" 
end

-----------------------------------------------------------------------------------------------------------

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_spell_prism == nil then modifier_item_horde_spell_prism = class({}) end

function modifier_item_horde_spell_prism:IsHidden()			return true end
function modifier_item_horde_spell_prism:IsPurgable()		return false end
function modifier_item_horde_spell_prism:RemoveOnDeath()	return false end
function modifier_item_horde_spell_prism:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end
-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_spell_prism:OnCreated()
	local hAbility = self:GetAbility()

	self.nCooldownReduction = hAbility:GetSpecialValueFor("bonus_cooldown")
	self.nAttributes = hAbility:GetSpecialValueFor("bonus_all_stats")
	self.nManaRegen = hAbility:GetSpecialValueFor("mana_regen")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_spell_prism:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_spell_prism:GetModifierBonusStats_Agility()
	return self.nAttributes
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_spell_prism:GetModifierBonusStats_Strength()
	return self.nAttributes
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_spell_prism:GetModifierBonusStats_Intellect()
	return self.nAttributes
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_spell_prism:GetModifierConstantManaRegen()
	return self.nManaRegen
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_spell_prism:GetModifierPercentageCooldown()
	return self.nCooldownReduction
end