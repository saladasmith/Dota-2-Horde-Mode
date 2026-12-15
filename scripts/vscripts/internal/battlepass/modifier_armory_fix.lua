if modifier_armory_fix == nil then modifier_armory_fix = class({}) end
--------------------------------------------------------------------------------

function modifier_armory_fix:IsHidden()			return true end
function modifier_armory_fix:IsPurgable()		return false end
function modifier_armory_fix:IsPurgeException()	return false end
function modifier_armory_fix:RemoveOnDeath()	return false end
function modifier_armory_fix:IsDebuff()			return false end
function modifier_armory_fix:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_armory_fix:OnCreated(kv)
	if IsServer() then
		self.sModel = self:GetParent():GetModelName()
	end
end

function modifier_armory_fix:DeclareFunctions()
    return {MODIFIER_PROPERTY_MODEL_CHANGE}
end

--------------------------------------------------------------------------------

function modifier_armory_fix:GetModifierModelChange()
    return self.sModel
end

--------------------------------------------------------------------------------