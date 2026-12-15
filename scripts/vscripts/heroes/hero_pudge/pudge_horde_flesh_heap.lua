LinkLuaModifier("modifier_pudge_horde_flesh_heap", 			"heroes/hero_pudge/pudge_horde_flesh_heap", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

pudge_horde_flesh_heap = class({})

--------------------------------------------------------------------------------

function pudge_horde_flesh_heap:GetIntrinsicModifierName()
	return "modifier_pudge_horde_flesh_heap"
end

--------------------------------------------------------------------------------

function pudge_horde_flesh_heap:OnUnStolen()
	if IsServer() then
		self:GetCaster():CalculateStatBonus(true)
	end
end

--------------------------------------------------------------------------------

function pudge_horde_flesh_heap:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("flesh_heap_range")
end

--------------------------------------------------------------------------------

modifier_pudge_horde_flesh_heap = class({})

--------------------------------------------------------------------------------

function modifier_pudge_horde_flesh_heap:IsPurgable()		return false end
function modifier_pudge_horde_flesh_heap:RemoveOnDeath() 	return false end
function modifier_pudge_horde_flesh_heap:IsPermanent()	 	return true end
function modifier_pudge_horde_flesh_heap:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_pudge_horde_flesh_heap:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.flStrengthPerStack = hAbility:GetSpecialValueFor("flesh_heap_strength_buff_amount")
	self.nRadius = hAbility:GetSpecialValueFor("flesh_heap_range")
	self.nMaxStacks = hAbility:GetSpecialValueFor("max_stacks")
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_flesh_heap:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.flStrengthPerStack = hAbility:GetSpecialValueFor("flesh_heap_strength_buff_amount")
	self.nRadius = hAbility:GetSpecialValueFor("flesh_heap_range")
	self.nMaxStacks = hAbility:GetSpecialValueFor("max_stacks")
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_flesh_heap:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_DEATH
	}
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_flesh_heap:GetModifierBonusStats_Strength()
	return self:GetStackCount() * self.flStrengthPerStack
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_flesh_heap:GetModifierMagicalResistanceBonus()
	return self.nMagicResistance
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_flesh_heap:OnDeath(params)
	if IsServer() then

		local hUnit = params.unit
		local hParent = self:GetParent()

		if not hParent or not hUnit or hParent:GetTeamNumber() == hUnit:GetTeamNumber() or hUnit:IsBuilding() or hUnit:IsOther() then
			return 0
		end

		local flDistance = (hUnit:GetAbsOrigin() - hParent:GetAbsOrigin()):Length2D()

		if flDistance <= self.nRadius and self:GetStackCount() < self.nMaxStacks then
			self:IncrementStackCount()
			hParent:CalculateStatBonus(true)
		end

	end
end