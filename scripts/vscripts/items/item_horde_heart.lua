LinkLuaModifier("modifier_item_horde_heart", 			"items/item_horde_heart", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_undying_heart", 	"items/item_horde_heart", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------

if item_horde_heart == nil then item_horde_heart = class({}) end
item_horde_undying_heart = item_horde_heart

------------------------------------------------------------------------------------------


function item_horde_heart:GetIntrinsicModifierName()
	return "modifier_item_horde_heart"
end

------------------------------------------------------------------------------------------

if modifier_item_horde_heart == nil then modifier_item_horde_heart = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_heart:IsHidden()		return true end
function modifier_item_horde_heart:IsPurgable()		return false end
function modifier_item_horde_heart:RemoveOnDeath()	return false end
function modifier_item_horde_heart:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------

function modifier_item_horde_heart:OnCreated()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.nStrength = hAbility:GetSpecialValueFor("bonus_strength")
	self.nHealthRegen = hAbility:GetSpecialValueFor("health_regen_pct")

	if not IsServer() then return end

	Timers:CreateTimer(FrameTime(), function() 
		for _, hModifier in pairs(hParent:FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end

		if hAbility:GetSpecialValueFor("minus_agility") > 0 then
			hParent:AddNewModifier(hParent, hAbility, "modifier_item_horde_undying_heart", {})
		end
	end)
end

------------------------------------------------------------------------------------------

function modifier_item_horde_heart:OnRefresh()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	
	self.nStrength = hAbility:GetSpecialValueFor("bonus_strength")
	self.nHealth = hAbility:GetSpecialValueFor("bonus_health")
	self.nHealthRegen = hAbility:GetSpecialValueFor("health_regen_pct")

	if not IsServer() then return end

	if hAbility:GetSpecialValueFor("minus_agility") > 0 then
		hParent:AddNewModifier(hParent, hAbility, "modifier_item_horde_undying_heart", {})
	end

	for _, hModifier in pairs(hParent:FindAllModifiersByName(self:GetName())) do
		hModifier:GetAbility():SetSecondaryCharges(_)
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_heart:OnDestroy()
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	for _, hModifier in pairs(hParent:FindAllModifiersByName(self:GetName())) do
		hModifier:GetAbility():SetSecondaryCharges(_)
	end

	if hAbility:GetSecondaryCharges() == 1 then
		hParent:RemoveModifierByName("modifier_item_horde_undying_heart")
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_heart:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_heart:GetModifierBonusStats_Strength()
	return self.nStrength
end 

------------------------------------------------------------------------------------------

function modifier_item_horde_heart:GetModifierHealthRegenPercentage()
	if self:GetAbility() and self:GetAbility():GetSecondaryCharges() == 1 and not self:GetParent():IsIllusion() then
		return self.nHealthRegen
	end
end

------------------------------------------------------------------------------------------

if modifier_item_horde_undying_heart == nil then modifier_item_horde_undying_heart = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_undying_heart:IsHidden()		return true end
function modifier_item_horde_undying_heart:IsPurgable()		return false end
function modifier_item_horde_undying_heart:RemoveOnDeath()	return false end

------------------------------------------------------------------------------------------

function modifier_item_horde_undying_heart:OnCreated()
	local ability = self:GetAbility()

	self.agi_reduction = ability:GetSpecialValueFor("minus_agility")
	self.int_reduction = ability:GetSpecialValueFor("minus_intelligence")

	self.infested_agi = 0
	self.infested_int = 0

	if not IsServer() then return end

	if self:GetParent().CalculateStatBonus then
		self:GetParent():CalculateStatBonus(true)
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_undying_heart:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_undying_heart:GetModifierBonusStats_Agility()
	if self:GetAbility() then
		local attribute = 0
		if self.stat_check ~= true then
			self.stat_check = true
			attribute = self:GetParent():GetAgility()
			self.stat_check = false
		end
		self.infested_agi = attribute * -self.agi_reduction / 100
		return self.infested_agi
	end 
end

------------------------------------------------------------------------------------------

function modifier_item_horde_undying_heart:GetModifierBonusStats_Intellect()
	if self:GetAbility() then
		local attribute = 0
		if self.stat_check ~= true then
			self.stat_check = true
			attribute = self:GetParent():GetIntellect(true)
			self.stat_check = false
		end
		self.infested_int = attribute * -self.int_reduction / 100
		return self.infested_int
	end 
end 

------------------------------------------------------------------------------------------

function modifier_item_horde_undying_heart:GetModifierBonusStats_Strength()
	return (self.infested_agi + self.infested_int) * -1
end