-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_horde_pirate_hat == nil then item_horde_pirate_hat = class({}) end
LinkLuaModifier( "modifier_item_horde_pirate_hat", "items/item_horde_pirate_hat.lua", LUA_MODIFIER_MOTION_NONE )	-- Item stats



function item_horde_pirate_hat:GetIntrinsicModifierName()
	return "modifier_item_horde_pirate_hat" end



if modifier_item_horde_pirate_hat == nil then modifier_item_horde_pirate_hat = class({}) end




function modifier_item_horde_pirate_hat:IsHidden()		return true end
function modifier_item_horde_pirate_hat:IsPurgable()		return false end
function modifier_item_horde_pirate_hat:RemoveOnDeath()	return false end
function modifier_item_horde_pirate_hat:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end


function modifier_item_horde_pirate_hat:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
	}
end 

function modifier_item_horde_pirate_hat:GetPriority()
	return MODIFIER_PRIORITY_LOW
end

function modifier_item_horde_pirate_hat:GetModifierAttackSpeedBonus_Constant()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	end 
end

function modifier_item_horde_pirate_hat:GetModifierMoveSpeedBonus_Constant()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_ms")
	end 
end 

function modifier_item_horde_pirate_hat:GetModifierBaseAttackTimeConstant()
	if self.bat_check ~= true then
		self.bat_check = true
        local current_bat = self:GetParent():GetBaseAttackTime()
        
        local bat_reduction = self:GetAbility():GetSpecialValueFor("bat_reduction")
        local new_bat = current_bat - bat_reduction
        self.bat_check = false
        return new_bat
    end
end 
