LinkLuaModifier("modifier_skywrath_mage_horde_staff_of_the_scion", 			"heroes/hero_skywrath_mage/skywrath_mage_horde_staff_of_the_scion", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_skywrath_mage_horde_staff_of_the_scion_bonus", 	"heroes/hero_skywrath_mage/skywrath_mage_horde_staff_of_the_scion", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

skywrath_mage_horde_staff_of_the_scion = class({})

--------------------------------------------------------------------------------

function skywrath_mage_horde_staff_of_the_scion:Spawn()
	if IsClient() then return end
	self:SetLevel(1)
end

--------------------------------------------------------------------------------

function skywrath_mage_horde_staff_of_the_scion:GetIntrinsicModifierName()
    return "modifier_skywrath_mage_horde_staff_of_the_scion"
end

--------------------------------------------------------------------------------

modifier_skywrath_mage_horde_staff_of_the_scion = class({})

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion:IsPurgable()		return false end
function modifier_skywrath_mage_horde_staff_of_the_scion:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion:OnCreated(kv)
	self.nDuration = self:GetAbility():GetSpecialValueFor("stack_duration")
end


--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion:OnTakeDamage(event)
	if not IsServer() then return end
	local hAttacker = event.attacker
	local hTarget = event.unit
	local nCategory = event.damage_category 
	local hInflictor = event.inflictor
	
	if hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() or nCategory ~= DOTA_DAMAGE_CATEGORY_SPELL or not hInflictor or hInflictor:IsItem() then
		return
	end

	hAttacker:AddNewModifier(hAttacker, self:GetAbility(), "modifier_skywrath_mage_horde_staff_of_the_scion_bonus", {duration = self.nDuration})
end

--------------------------------------------------------------------------------

modifier_skywrath_mage_horde_staff_of_the_scion_bonus = class({})

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion_bonus:IsPurgable()		return false end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion_bonus:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nIntellectPerStack = hAbility:GetSpecialValueFor("bonus_intelligence")
	self.nDuration = hAbility:GetSpecialValueFor("stack_duration")

	if not IsServer() then return end
	self:SetStackCount(1)
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion_bonus:OnRefresh(kv)
	if not IsServer() then return end

	self:IncrementStackCount()

	Timers:CreateTimer(self.nDuration, function()
		if self and not self:IsNull() then
			self:DecrementStackCount()
		end
	end)
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion_bonus:DeclareFunctions()
	return {MODIFIER_PROPERTY_STATS_INTELLECT_BONUS}
end

--------------------------------------------------------------------------------

function modifier_skywrath_mage_horde_staff_of_the_scion_bonus:GetModifierBonusStats_Intellect()
	return self.nIntellectPerStack * self:GetStackCount()
end