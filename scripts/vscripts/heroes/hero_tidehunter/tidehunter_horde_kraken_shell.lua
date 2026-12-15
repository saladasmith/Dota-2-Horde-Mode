LinkLuaModifier("modifier_tidehunter_horde_kraken_shell",	"heroes/hero_tidehunter/tidehunter_horde_kraken_shell.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

tidehunter_horde_kraken_shell = class({})
--------------------------------------------------------------------------------

function tidehunter_horde_kraken_shell:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_tidehunter/tidehunter_krakenshell_purge.vpcf", context)
end

--------------------------------------------------------------------------------

function tidehunter_horde_kraken_shell:GetIntrinsicModifierName()
    return "modifier_tidehunter_horde_kraken_shell"
end

--------------------------------------------------------------------------------

modifier_tidehunter_horde_kraken_shell = class({})

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_kraken_shell:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_kraken_shell:DeclareFunctions()
	return {		
		MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_kraken_shell:GetModifierPhysical_ConstantBlock()
	return self:GetAbility():GetSpecialValueFor("damage_reduction") + self:GetAbility():GetSpecialValueFor("bonus_reduction_per_kill") * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_kraken_shell:OnDeath(event)
	if IsClient() then return end
	local hUnit = event.unit
	local hCaster = self:GetCaster()

	if not hUnit or not hUnit:HasModifier("modifier_tidehunter_anchor_smash") then return end

	if self:GetAbility():GetSpecialValueFor("bonus_reduction_per_kill") == 0 or not hCaster:IsAlive() then return end
	self:IncrementStackCount()
end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_kraken_shell:OnTooltip()
	return self:GetAbility():GetSpecialValueFor("bonus_reduction_per_kill") * self:GetStackCount()
end