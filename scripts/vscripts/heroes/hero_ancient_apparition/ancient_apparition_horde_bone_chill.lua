LinkLuaModifier( "modifier_ancient_apparition_horde_bone_chill", "heroes/hero_ancient_apparition/ancient_apparition_horde_bone_chill", LUA_MODIFIER_MOTION_NONE )

------------------------------------------------------------------------------

if ancient_apparition_horde_bone_chill == nil then
	ancient_apparition_horde_bone_chill = class({})
end

function ancient_apparition_horde_bone_chill:BoneChill(hTarget)
	hTarget:AddNewModifier(self:GetCaster(), self, "modifier_ancient_apparition_horde_bone_chill", {duration = self:GetSpecialValueFor("duration") * (1 - hTarget:GetStatusResistance())})
end

------------------------------------------------------------------------------

if modifier_ancient_apparition_horde_bone_chill == nil then
	modifier_ancient_apparition_horde_bone_chill = class({})
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_bone_chill:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nMoveSlow = -hAbility:GetSpecialValueFor("movement_slow_pct")
	self.nAttackSlow = -hAbility:GetSpecialValueFor("attack_speed_reduction")
	
	if IsClient() then return end
	self:SetStackCount(1)
	Timers:CreateTimer(self:GetDuration(), function()
		if self and not self:IsNull() then self:DecrementStackCount() end			
	end)
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_bone_chill:OnRefresh()
	if IsClient() then return end
	self:IncrementStackCount()
	Timers:CreateTimer(self:GetDuration(), function()
		if self and not self:IsNull() then self:DecrementStackCount() end			
	end)
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_bone_chill:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

------------------------------------------------------------------------------

function modifier_ancient_apparition_horde_bone_chill:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow * self:GetStackCount()
end

function modifier_ancient_apparition_horde_bone_chill:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSlow * self:GetStackCount()
end