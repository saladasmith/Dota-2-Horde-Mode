LinkLuaModifier("modifier_item_horde_apex", "items/item_horde_apex.lua", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------------------------------

if item_horde_apex == nil then item_horde_apex = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_horde_apex:GetIntrinsicModifierName()
	return "modifier_item_horde_apex" 
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_apex == nil then modifier_item_horde_apex = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:IsHidden()		return true end
function modifier_item_horde_apex:IsPurgable()		return false end
function modifier_item_horde_apex:RemoveOnDeath()	return false end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:constructor()
	self.nPrimaryAttributeType = DOTA_ATTRIBUTE_MAX
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:OnCreated()
	if not IsServer() then return end
	self.nPrimaryAttributeType = self:GetParent():GetPrimaryAttribute()
	self:SetHasCustomTransmitterData(true)
	self:SendBuffRefreshToClients()
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:AddCustomTransmitterData()
	return {type = self.nPrimaryAttributeType}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:HandleCustomTransmitterData(hData)
	self.nPrimaryAttributeType = hData.nPrimaryAttributeType
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
	}
end 

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:GetCurrentAttributeTypeValue(nAttribute)
	local nValue = 0

	if self.bChecking ~= true then
		self.bChecking = true
		nValue = AttributeFuncWrap[nAttribute](self:GetParent())
		self.bChecking = false
	end

	return nValue
end

function modifier_item_horde_apex:GetModifierBonusStats_Strength()
	if self:GetAbility() then
		return self:GetBonusStatsFromAttribute(self:GetCurrentAttributeTypeValue(DOTA_ATTRIBUTE_STRENGTH), DOTA_ATTRIBUTE_STRENGTH)
	end 
end 

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:GetModifierBonusStats_Agility()
	if self:GetAbility() then
		return self:GetBonusStatsFromAttribute(self:GetCurrentAttributeTypeValue(DOTA_ATTRIBUTE_AGILITY), DOTA_ATTRIBUTE_AGILITY)
	end 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:GetModifierBonusStats_Intellect()
	if self:GetAbility() then
		return self:GetBonusStatsFromAttribute(self:GetCurrentAttributeTypeValue(DOTA_ATTRIBUTE_INTELLECT), DOTA_ATTRIBUTE_INTELLECT)
	end 
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_apex:GetBonusStatsFromAttribute(nValue, nAttributeType)
	local hAbility = self:GetAbility()

	if self.nPrimaryAttributeType == DOTA_ATTRIBUTE_ALL then
		return hAbility:GetSpecialValueFor("primary_stat_universal") + (nValue * hAbility:GetSpecialValueFor("primary_stat_pct_universal") / 100)
	elseif self.nPrimaryAttributeType == nAttributeType then
		return hAbility:GetSpecialValueFor("primary_stat") + (nValue * hAbility:GetSpecialValueFor("primary_stat_pct") / 100)
	end

	return 0
end