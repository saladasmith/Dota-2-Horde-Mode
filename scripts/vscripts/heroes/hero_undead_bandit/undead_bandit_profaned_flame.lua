LinkLuaModifier("modifier_undead_bandit_profaned_flame", 	"heroes/hero_undead_bandit/undead_bandit_profaned_flame", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

undead_bandit_profaned_flame = class({})

--------------------------------------------------------------------------------

function undead_bandit_profaned_flame:Spawn()
	if not IsServer() then return end
	self:SetLevel(1)
end

--------------------------------------------------------------------------------

function undead_bandit_profaned_flame:GetFlameRespawnTimePercent()
	return (100 - self:GetSpecialValueFor("respawn_time_reduction")) / 100
end

--------------------------------------------------------------------------------

function undead_bandit_profaned_flame:GetIntrinsicModifierName()
	return "modifier_undead_bandit_profaned_flame"
end

--------------------------------------------------------------------------------

modifier_undead_bandit_profaned_flame = class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_profaned_flame:IsHidden() 		return true end
function modifier_undead_bandit_profaned_flame:IsPurgable() 	return false end

--------------------------------------------------------------------------------

function modifier_undead_bandit_profaned_flame:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nStatusResistance = hAbility:GetSpecialValueFor("status_resistance")
	self.nDamageResistance = -hAbility:GetSpecialValueFor("damage_resistance")
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_profaned_flame:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_profaned_flame:GetModifierStatusResistanceStacking()
	return not self:GetParent():PassivesDisabled() and self.nStatusResistance or 0
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_profaned_flame:GetModifierIncomingDamage_Percentage()
	return not self:GetParent():PassivesDisabled() and self.nDamageResistance or 0
end