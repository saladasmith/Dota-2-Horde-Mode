LinkLuaModifier("modifier_silencer_horde_brain_drain", "heroes/hero_silencer/silencer_horde_brain_drain", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

if silencer_horde_brain_drain == nil then
	silencer_horde_brain_drain = class({})
end

--------------------------------------------------------------------------------

function silencer_horde_brain_drain:GetIntrinsicModifierName()
	return "modifier_silencer_horde_brain_drain"
end

--------------------------------------------------------------------------------

modifier_silencer_horde_brain_drain = class({})

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:IsPurgable() 		return false end
function modifier_silencer_horde_brain_drain:RemoveOnDeath() 	return false end
function modifier_silencer_horde_brain_drain:IsPermanent()	 	return true end

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nRange = hAbility:GetSpecialValueFor("permanent_int_steal_range")
	self.nIntPerStack = hAbility:GetSpecialValueFor("permanent_int_steal_amount")
	self.nMaxStacks = hAbility:GetSpecialValueFor("max_stacks")
	self.nDamagePct = hAbility:GetSpecialValueFor("damage_pct")
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:OnRefresh(kv)
	self:OnCreated(kv)
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:GetModifierBonusStats_Intellect()
	return self:GetStackCount() * self.nIntPerStack
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:GetModifierIncomingDamage_Percentage(event)
	if not event or not event.attacker then return end
	if event.attacker:IsSilenced() then return -self.nDamagePct end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:GetModifierDamageOutgoing_Percentage(event)
	if not event or not event.target then return end
	if event.target:IsSilenced() then return self.nDamagePct end
end

--------------------------------------------------------------------------------

function modifier_silencer_horde_brain_drain:OnDeath(event)
	if IsClient() then return end
	local hUnit = event.unit

	if not hUnit or self:GetParent():GetTeamNumber() == hUnit:GetTeamNumber() or hUnit:IsBuilding() or hUnit:IsOther() then
		return 0
	end

	local nDistance = (hUnit:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D()
	
	if nDistance <= self.nRange and self:GetStackCount() < self.nMaxStacks then
		self:IncrementStackCount()
	end
end