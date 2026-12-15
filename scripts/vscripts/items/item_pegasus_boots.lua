-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_pegasus_boots == nil then item_pegasus_boots = class({}) end

LinkLuaModifier( "modifier_item_pegasus_boots", "items/item_pegasus_boots.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_pegasus_boots_active", "items/item_pegasus_boots.lua", LUA_MODIFIER_MOTION_NONE )

function item_pegasus_boots:Precache( context )
	PrecacheResource( "particle", "particles/items2_fx/phase_boots.vpcf", context )
	PrecacheResource( "particle", "particles/items/pegasus_boots/pegasus_feathers.vpcf", context )
end


function item_pegasus_boots:GetIntrinsicModifierName()
	return "modifier_item_pegasus_boots" 
end

function item_pegasus_boots:OnSpellStart()

	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("active_duration")
	EmitSoundOn("PegasusBoots.Active", caster)
	caster:AddNewModifier(caster, self, "modifier_item_pegasus_boots_active", {duration = duration})
end


------------------------------------------------------------------------------------------

if modifier_item_pegasus_boots == nil then modifier_item_pegasus_boots = class({}) end


function modifier_item_pegasus_boots:IsHidden()			return true end
function modifier_item_pegasus_boots:IsPurgable()		return false end
function modifier_item_pegasus_boots:RemoveOnDeath()		return false end
function modifier_item_pegasus_boots:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_pegasus_boots:AllowIllusionDuplicate()
	return true
end

function modifier_item_pegasus_boots:OnCreated()
	self.bonus_movement_speed = self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
	self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
	self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
end

function modifier_item_pegasus_boots:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,

	}
end

function modifier_item_pegasus_boots:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end

function modifier_item_pegasus_boots:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_pegasus_boots:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end


------------------------------------------------------------------------------------------

if modifier_item_pegasus_boots_active == nil then modifier_item_pegasus_boots_active = class({}) end


function modifier_item_pegasus_boots_active:IsHidden()			return false end
function modifier_item_pegasus_boots_active:IsPurgable()		return false end
function modifier_item_pegasus_boots_active:RemoveOnDeath()		return false end
function modifier_item_pegasus_boots_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_pegasus_boots_active:AllowIllusionDuplicate()
	return true
end

function modifier_item_pegasus_boots_active:OnCreated()
	self.active_speed = self:GetAbility():GetSpecialValueFor("active_speed")
	if not IsServer() then return end
	local parent = self:GetParent()
	local wings = "particles/items/pegasus_boots/pegasus_feathers.vpcf"
	local pfx = "particles/items2_fx/phase_boots.vpcf"
	if parent.phaseBootsFx ~= nil then
		pfx = parent.phaseBootsFx
	end
	local phaseFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, parent)

	local wingsFx = ParticleManager:CreateParticle(wings, PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(wingsFx, 3, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)

	self:AddParticle(phaseFx, false, false, -1, false, false)
	self:AddParticle(wingsFx, false, false, -1, false, false)
end

function modifier_item_pegasus_boots_active:CheckState()
	return {
		[MODIFIER_STATE_FLYING] = true,
		[MODIFIER_STATE_UNSLOWABLE] = true,
	}
end

function modifier_item_pegasus_boots_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT
	}
end

function modifier_item_pegasus_boots_active:GetModifierMoveSpeedBonus_Percentage()
	return self.active_speed
end

function modifier_item_pegasus_boots_active:GetModifierIgnoreMovespeedLimit()
	return 1
end

function modifier_item_pegasus_boots_active:GetTexture()
	return "item_pegasus_boots"
end
