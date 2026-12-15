if item_horde_phase_boots == nil then item_horde_phase_boots = class({}) end

--------------------------------------------------------------------------------

LinkLuaModifier( "modifier_item_horde_phase_boots", 		"items/item_horde_phase_boots", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_phase_boots_active", 	"items/item_horde_phase_boots", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function item_horde_phase_boots:Precache( context )
	PrecacheResource("particle", "particles/items2_fx/phase_boots.vpcf", context)
	
	PrecacheResource("particle", "particles/econ/events/ti6/phase_boots_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/phase_boots_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/phase_boots_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/phase_boots_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/phase_boots_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/phase_boots_spring_2021.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/phase_boots_fall_2021.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/phase_boots/phase_boots_fall_2022.vpcf", context)
end

--------------------------------------------------------------------------------

function item_horde_phase_boots:GetIntrinsicModifierName()
	return "modifier_item_horde_phase_boots" 
end

--------------------------------------------------------------------------------

function item_horde_phase_boots:OnSpellStart()

	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("phase_duration")
	EmitSoundOnEntityForPlayer("DOTA_Item.PhaseBoots.Activate", caster, caster:GetPlayerID())
	caster:AddNewModifier(caster, self, "modifier_item_horde_phase_boots_active", {duration = duration})
end

------------------------------------------------------------------------------------------

if modifier_item_horde_phase_boots == nil then modifier_item_horde_phase_boots = class({}) end

--------------------------------------------------------------------------------


function modifier_item_horde_phase_boots:IsHidden()			return true end
function modifier_item_horde_phase_boots:IsPurgable()		return false end
function modifier_item_horde_phase_boots:RemoveOnDeath()	return false end
function modifier_item_horde_phase_boots:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots:AllowIllusionDuplicate()
	return true
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots:OnCreated()
	self.bonus_movement_speed = self:GetAbility():GetSpecialValueFor("bonus_movement_speed")
	self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
	if not self:GetParent():IsMeleeAttacker() then
		self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage_range")
	else
		self.bonus_damage = self:GetAbility():GetSpecialValueFor("bonus_damage_melee")
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

------------------------------------------------------------------------------------------

if modifier_item_horde_phase_boots_active == nil then modifier_item_horde_phase_boots_active = class({}) end

--------------------------------------------------------------------------------


function modifier_item_horde_phase_boots_active:IsHidden()			return false end
function modifier_item_horde_phase_boots_active:IsPurgable()		return false end
function modifier_item_horde_phase_boots_active:RemoveOnDeath()		return true end
function modifier_item_horde_phase_boots_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots_active:OnCreated()
	local parent = self:GetParent()
	if not parent:IsMeleeAttacker() then
		self.active_speed = self:GetAbility():GetSpecialValueFor("phase_movement_speed_range")
	else
		self.active_speed = self:GetAbility():GetSpecialValueFor("phase_movement_speed")
	end
	local pfx = "particles/items2_fx/phase_boots.vpcf"
	if parent.phaseBootsFx ~= nil then
		pfx = parent.phaseBootsFx
	end
	local phaseFx = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, parent)
	self:AddParticle(phaseFx, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots_active:CheckState()
	return {[MODIFIER_STATE_NO_UNIT_COLLISION] = true}
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots_active:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots_active:GetModifierMoveSpeedBonus_Percentage()
	return self.active_speed
end

--------------------------------------------------------------------------------

function modifier_item_horde_phase_boots_active:GetTexture()
	return "item_phase_boots"
end