LinkLuaModifier("modifier_item_horde_guardian_shell", 		"items/item_horde_guardian_shell.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

if item_horde_guardian_shell == nil then item_horde_guardian_shell = class({}) end

--------------------------------------------------------------------------------

function item_horde_guardian_shell:Precache(context)
	PrecacheResource("particle", "particles/items/item_guardian_shell_purge.vpcf", context)
end

--------------------------------------------------------------------------------

function item_horde_guardian_shell:GetIntrinsicModifierName()
	return "modifier_item_horde_guardian_shell" 
end

--------------------------------------------------------------------------------

if modifier_item_horde_guardian_shell == nil then modifier_item_horde_guardian_shell = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:IsHidden()		return true end
function modifier_item_horde_guardian_shell:IsPurgable()	return false end
function modifier_item_horde_guardian_shell:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:OnCreated(kv)
	if not self:GetAbility() then self:Destroy() return end

	local hAbility = self:GetAbility()

	self.nAttributes = hAbility:GetSpecialValueFor("all_stats")

	if not IsServer() then return end
	self:StartIntervalThink(0.1)
end

--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:OnIntervalThink()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	if not hAbility or not hAbility:IsCooldownReady() or hParent:IsIllusion() or hParent:IsMonkeyClone() then
		return
	end

	if not hParent:IsStunned() and not hParent:IsHexed() and not hParent:IsCommandRestricted() and not hParent:IsFrozen() then
		return
	end

	hAbility:UseResources(false, false, false, true)

	hParent:Purge(false, true, false, true, true)

	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/items/item_guardian_shell_purge.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	)

	EmitSoundOn("DOTA_Item.GuardianShell.Purge", hParent)
end
--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:CheckState()
	return {[MODIFIER_STATE_UNSLOWABLE] = true}
end

--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:GetModifierBonusStats_Agility()
	return self.nAttributes
end

--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:GetModifierBonusStats_Strength()
	return self.nAttributes
end

--------------------------------------------------------------------------------

function modifier_item_horde_guardian_shell:GetModifierBonusStats_Intellect()
	return self.nAttributes
end