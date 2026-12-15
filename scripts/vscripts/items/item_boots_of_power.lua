-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_boots_of_power == nil then item_boots_of_power = class({}) end
LinkLuaModifier( "modifier_item_boots_of_power", "items/item_boots_of_power.lua", LUA_MODIFIER_MOTION_NONE )



function item_boots_of_power:GetIntrinsicModifierName()
	return "modifier_item_boots_of_power" 
end



if modifier_item_boots_of_power == nil then modifier_item_boots_of_power = class({}) end


function modifier_item_boots_of_power:IsHidden()		return true end
function modifier_item_boots_of_power:IsPurgable()		return false end
function modifier_item_boots_of_power:RemoveOnDeath()	return false end
function modifier_item_boots_of_power:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end


function modifier_item_boots_of_power:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.bonus_movement_speed = self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
	self.bonus_all_stats = self:GetAbility():GetSpecialValueFor("bonus_all_stats")
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")

end

function modifier_item_boots_of_power:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_item_boots_of_power:GetModifierBonusStats_Agility()
	return self.bonus_all_stats
end

function modifier_item_boots_of_power:GetModifierBonusStats_Strength()
	return self.bonus_all_stats
end

function modifier_item_boots_of_power:GetModifierBonusStats_Intellect()
	return self.bonus_all_stats
end

function modifier_item_boots_of_power:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end

function modifier_item_boots_of_power:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end