LinkLuaModifier("modifier_storm_spirit_horde_galvanized", "heroes/hero_storm_spirit/storm_spirit_horde_galvanized.lua", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

if storm_spirit_horde_galvanized == nil then
	storm_spirit_horde_galvanized = class({})
end

--------------------------------------------------------------------------------

function storm_spirit_horde_galvanized:GetIntrinsicModifierName()
	return "modifier_storm_spirit_horde_galvanized"
end

--------------------------------------------------------------------------------

function storm_spirit_horde_galvanized:OnAbilityUpgrade(hUpgradeAbility)
	if hUpgradeAbility:GetName() == "storm_spirit_ball_lightning" then
		local hModifier = self:GetCaster():FindModifierByName(self:GetIntrinsicModifierName())

		if not hModifier then return end

		hModifier:SetStackCount(math.min(self:GetSpecialValueFor("max_charges"), hModifier:GetStackCount() + self:GetSpecialValueFor("charges_per_ult")))
	end
end

--------------------------------------------------------------------------------

modifier_storm_spirit_horde_galvanized = class({})

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_galvanized:IsHidden()			return self:GetStackCount() < 1 end
function modifier_storm_spirit_horde_galvanized:IsPurgable()		return false end
function modifier_storm_spirit_horde_galvanized:IsPermanent()		return true end
function modifier_storm_spirit_horde_galvanized:RemoveOnDeath()		return false end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_galvanized:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nManaPerStack = hAbility:GetSpecialValueFor("mp_per_kill")
	self.nRadius = hAbility:GetSpecialValueFor("aoe")
	self.nDeathStacks = hAbility:GetSpecialValueFor("charges_per_death") / 100
	self.nMaxStacks = hAbility:GetSpecialValueFor("max_charges")

	if IsClient() then return end

	if self:GetParent():IsIllusion() then self:Destroy() end
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_galvanized:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_galvanized:GetModifierConstantManaRegen()
	return self.nManaPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_storm_spirit_horde_galvanized:OnDeath(event)
	if IsClient() then return end
	local hAttacker = event.attacker
	local hUnit = event.unit
	local hInflictor = event.inflictor

	if hUnit == self:GetParent() then
		self:SetStackCount(math.max(0, math.floor(self:GetStackCount() - (self:GetStackCount() * self.nDeathStacks))))
		return
	end

	if self:GetParent():PassivesDisabled() then return end

	if hAttacker ~= self:GetParent() and (hUnit:GetOrigin() - self:GetParent():GetOrigin()):Length2D() > self.nRadius then return end

	self:SetStackCount(math.min(self.nMaxStacks, self:GetStackCount() + 1))
end