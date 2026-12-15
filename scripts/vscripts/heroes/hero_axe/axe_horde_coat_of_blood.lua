LinkLuaModifier("modifier_axe_horde_coat_of_blood", "heroes/hero_axe/axe_horde_coat_of_blood.lua", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

if axe_horde_coat_of_blood == nil then
	axe_horde_coat_of_blood = class({})
end

--------------------------------------------------------------------------------

function axe_horde_coat_of_blood:GetIntrinsicModifierName()
	return "modifier_axe_horde_coat_of_blood"
end

--------------------------------------------------------------------------------

modifier_axe_horde_coat_of_blood = class({})

--------------------------------------------------------------------------------

function modifier_axe_horde_coat_of_blood:IsHidden()			return self:GetStackCount() < 1 end
function modifier_axe_horde_coat_of_blood:IsPurgable()			return false end
function modifier_axe_horde_coat_of_blood:IsPermanent()			return true end
function modifier_axe_horde_coat_of_blood:RemoveOnDeath()		return false end

--------------------------------------------------------------------------------

function modifier_axe_horde_coat_of_blood:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nArmorPerStack = hAbility:GetSpecialValueFor("armor_per_kill")
	self.nCullingMult = hAbility:GetSpecialValueFor("culling_blade_multiplier")
	self.nMaxStacks = hAbility:GetSpecialValueFor("max_stacks")	
end

--------------------------------------------------------------------------------

function modifier_axe_horde_coat_of_blood:OnRefresh(kv)
	self.nArmorPerStack = self:GetAbility():GetSpecialValueFor("armor_per_kill")
end

--------------------------------------------------------------------------------

function modifier_axe_horde_coat_of_blood:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_axe_horde_coat_of_blood:GetModifierPhysicalArmorBonus()
	return self.nArmorPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_axe_horde_coat_of_blood:OnDeath(event)
	if IsClient() then return end
	local hAttacker = event.attacker
	local hUnit = event.unit
	local hInflictor = event.inflictor

	if hAttacker ~= self:GetParent() or not hUnit then return end

	local nStacks = (hInflictor and hInflictor:GetName() == "axe_horde_culling_blade") and self.nCullingMult or 1

	self:SetStackCount(math.min(self.nMaxStacks, self:GetStackCount() + nStacks))
end