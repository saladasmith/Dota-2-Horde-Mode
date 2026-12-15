LinkLuaModifier("modifier_item_horde_octarine_core", "items/item_horde_octarine_core", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------

if item_horde_octarine_core == nil then item_horde_octarine_core = class({}) end

-----------------------------------------------------------------------------------

function item_horde_octarine_core:GetIntrinsicModifierName()
	return "modifier_item_horde_octarine_core"
end

-----------------------------------------------------------------------------------

if modifier_item_horde_octarine_core == nil then modifier_item_horde_octarine_core = class({}) end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:IsHidden()		return true end
function modifier_item_horde_octarine_core:IsPurgable()		return false end
function modifier_item_horde_octarine_core:RemoveOnDeath()	return false end
function modifier_item_horde_octarine_core:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:OnCreated()
	if IsServer() then
        if not self:GetAbility() then self:Destroy() end
		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
    end
end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:OnDestroy()
	if IsServer() then
		for _, mod in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			mod:GetAbility():SetSecondaryCharges(_)
		end
	end
end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:GetModifierPercentageCooldown()
	if self:GetAbility() and self:GetAbility():GetSecondaryCharges() == 1 and not self:GetParent():HasModifier("modifier_item_elysian_core") then
		return self:GetAbility():GetSpecialValueFor("bonus_cooldown")
	end
end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:GetModifierHealthBonus()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_health")
	end
end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:GetModifierManaBonus()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_mana")
	end
end

-----------------------------------------------------------------------------------

function modifier_item_horde_octarine_core:GetModifierConstantManaRegen()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_mana_regen")
	end
end