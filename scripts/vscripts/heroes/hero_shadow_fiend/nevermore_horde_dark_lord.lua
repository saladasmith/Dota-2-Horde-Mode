LinkLuaModifier("modifier_nevermore_horde_dark_lord", 		"heroes/hero_shadow_fiend/nevermore_horde_dark_lord", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_nevermore_horde_dark_lord_aura", 	"heroes/hero_shadow_fiend/nevermore_horde_dark_lord", LUA_MODIFIER_MOTION_NONE)

---------------------------------------------------------------------

if nevermore_horde_dark_lord == nil then
	nevermore_horde_dark_lord = class({})
end

---------------------------------------------------------------------

function nevermore_horde_dark_lord:GetIntrinsicModifierName()
	return "modifier_nevermore_horde_dark_lord_aura"
end

---------------------------------------------------------------------

if modifier_nevermore_horde_dark_lord_aura == nil then
	modifier_nevermore_horde_dark_lord_aura = class({})
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord_aura:IsHidden() 					return self:GetStackCount() == 0 end
function modifier_nevermore_horde_dark_lord_aura:IsPurgable()					return false end
function modifier_nevermore_horde_dark_lord_aura:IsAura()						return true end
function modifier_nevermore_horde_dark_lord_aura:IsAuraActiveOnDeath()			return false end
function modifier_nevermore_horde_dark_lord_aura:GetAuraRadius()				return self.radius end
function modifier_nevermore_horde_dark_lord_aura:GetAuraSearchFlags()			return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_nevermore_horde_dark_lord_aura:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_nevermore_horde_dark_lord_aura:GetAuraSearchType()			return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_nevermore_horde_dark_lord_aura:GetModifierAura()				return "modifier_nevermore_horde_dark_lord" end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord_aura:OnCreated(kv)
	local ability = self:GetAbility()

	
	self.radius = ability:GetSpecialValueFor("presence_radius")
	self.bonus_armor_per_stack = -ability:GetSpecialValueFor("bonus_armor_per_stack")
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord_aura:DeclareFunctions()
	return {MODIFIER_PROPERTY_TOOLTIP}
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord_aura:OnTooltip()
	return self.bonus_armor_per_stack * self:GetStackCount()
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord_aura:OnRefresh(kv)
	self:OnCreated(kv)
end

---------------------------------------------------------------------

if modifier_nevermore_horde_dark_lord == nil then
	modifier_nevermore_horde_dark_lord = class({})
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord:OnCreated(kv)
	local ability = self:GetAbility()

	self.armor_reduction = ability:GetSpecialValueFor("presence_armor_reduction")
	self.bonus_armor_per_stack = -ability:GetSpecialValueFor("bonus_armor_per_stack")
	self.stack_duration = ability:GetSpecialValueFor("kill_buff_duration")
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_EVENT_ON_DEATH
	}
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord:GetModifierPhysicalArmorBonus()
	return self.armor_reduction + self:GetCaster():GetModifierStackCount("modifier_nevermore_horde_dark_lord_aura", self:GetCaster()) * self.bonus_armor_per_stack
end

---------------------------------------------------------------------

function modifier_nevermore_horde_dark_lord:OnDeath(event)
	if not IsServer() then return end
	
	local unit = event.unit

	if unit ~= self:GetParent() then return end

	local modifier = self:GetCaster():FindModifierByName("modifier_nevermore_horde_dark_lord_aura")

	if not modifier then return end

	modifier:IncrementStackCount()

	Timers:CreateTimer(self.stack_duration, function()
		if modifier and not modifier:IsNull() then
			modifier:DecrementStackCount()
		end
	end)
end