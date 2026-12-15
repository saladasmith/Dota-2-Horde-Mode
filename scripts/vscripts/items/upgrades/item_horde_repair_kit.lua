-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_horde_repair_kit == nil then item_horde_repair_kit = class({}) end

LinkLuaModifier( "modifier_item_horde_repair_kit", "items/upgrades/item_horde_repair_kit.lua", LUA_MODIFIER_MOTION_NONE )

function item_horde_repair_kit:Precache( context )
	PrecacheResource( "particle", "particles/items5_fx/repair_kit.vpcf", context )
end


function item_horde_repair_kit:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local duration = self:GetSpecialValueFor("duration")
	target:AddNewModifier(caster, self, "modifier_item_horde_repair_kit", {duration = duration})
	EmitSoundOn("DOTA_Item.RepairKit.Target", target)
	GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] = (GameRules.BuildingsUpgradeCounter[caster:GetPlayerOwnerID()] or 0) + nUpgradesCost[self:GetAbilityName()]
	self:SpendCharge(FrameTime())
end

------------------------------------------------------------------------------------------

if modifier_item_horde_repair_kit == nil then modifier_item_horde_repair_kit = class({}) end


function modifier_item_horde_repair_kit:IsHidden()			return false end
function modifier_item_horde_repair_kit:IsPurgable()		return false end
function modifier_item_horde_repair_kit:RemoveOnDeath()		return true end
function modifier_item_horde_repair_kit:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_repair_kit:OnCreated()
	self.heal_percent = self:GetAbility():GetSpecialValueFor("heal_percent")
	self.armor_bonus = self:GetAbility():GetSpecialValueFor("armor_bonus")
	self.duration = self:GetAbility():GetSpecialValueFor("duration")
	self.actual_heal = self.heal_percent / self.duration
	if not IsServer() then return end
	local parent = self:GetParent()
	local pfx = "particles/items5_fx/repair_kit.vpcf"
	if parent:IsAncient() then
		pfx = "particles/items5_fx/repair_kit_ancient.vpcf"
	end
	local repairFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN, parent)
	ParticleManager:SetParticleControl(repairFx, 0, parent:GetAbsOrigin())
	ParticleManager:SetParticleControl(repairFx, 1, parent:GetAbsOrigin())
	self:AddParticle(repairFx, false, false, -1, false, false)
end

function modifier_item_horde_repair_kit:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE
	}
end

function modifier_item_horde_repair_kit:GetModifierPhysicalArmorBonus()
	return self.armor_bonus
end

function modifier_item_horde_repair_kit:GetModifierHealthRegenPercentage()
	return self.actual_heal
end

function modifier_item_horde_repair_kit:GetEffectName()
	if self:GetParent():IsAncient() then
		return "particles/items5_fx/repair_kit_ancient.vpcf"
	else
		return "particles/items5_fx/repair_kit.vpcf"
	end
end

function modifier_item_horde_repair_kit:GetEffectAttachType()
	return PATTACH_ABSORIGIN
end

function modifier_item_horde_repair_kit:GetTexture()
	return "item_repair_kit"
end