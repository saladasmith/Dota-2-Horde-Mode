LinkLuaModifier( "modifier_item_boots_of_agility", "items/item_boots_of_agility.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_boots_of_agility_active", "items/item_boots_of_agility.lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

if item_boots_of_agility == nil then item_boots_of_agility = class({}) end

--------------------------------------------------------------------------------

function item_boots_of_agility:GetIntrinsicModifierName()
	return "modifier_item_boots_of_agility" 
end

--------------------------------------------------------------------------------

function item_boots_of_agility:OnSpellStart()
	local duration = self:GetSpecialValueFor("active_duration")
	local caster = self:GetCaster()
	caster:AddNewModifier(caster, self, "modifier_item_boots_of_agility_active", {duration = duration})
	EmitSoundOn("AgilityBoots.Active", caster)
end

--------------------------------------------------------------------------------

if modifier_item_boots_of_agility == nil then modifier_item_boots_of_agility = class({}) end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:IsHidden()		return true end
function modifier_item_boots_of_agility:IsPurgable()	return false end
function modifier_item_boots_of_agility:RemoveOnDeath()	return false end
function modifier_item_boots_of_agility:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:OnCreated()
	local hAbility = self:GetAbility()

	self.bonus_movement_speed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.bonus_agility = hAbility:GetSpecialValueFor("bonus_agility")
	self.bonus_strength = hAbility:GetSpecialValueFor("bonus_strength")
	self.bonus_intellect = hAbility:GetSpecialValueFor("bonus_intellect")
	self.bonus_attack_speed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.bonus_armor = hAbility:GetSpecialValueFor("bonus_armor")
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:GetModifierBonusStats_Agility()
	return self.bonus_agility
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

--------------------------------------------------------------------------------

if modifier_item_boots_of_agility_active == nil then modifier_item_boots_of_agility_active = class({}) end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility_active:IsHidden()		return false end
function modifier_item_boots_of_agility_active:IsPurgable()		return false end
function modifier_item_boots_of_agility_active:RemoveOnDeath()	return true end
function modifier_item_boots_of_agility_active:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility_active:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.active_armor = hAbility:GetSpecialValueFor("active_armor")
	self.active_evasion = hAbility:GetSpecialValueFor("active_evasion")
	self.active_move_speed = hAbility:GetSpecialValueFor("active_move_speed")

	if not IsServer() then return end

    local nActiveFX = ParticleManager:CreateParticle("particles/items/agility_boots/agility_boots.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
    ParticleManager:SetParticleControl(nActiveFX, 1, Vector(hParent:GetModelRadius(), 1, 1))
    self:AddParticle(nActiveFX, false, false, -1, false, false)    
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT
	}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility_active:GetModifierPhysicalArmorBonus()
	return self.active_armor
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility_active:GetModifierMoveSpeedBonus_Percentage()
	return self.active_move_speed
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility_active:GetModifierEvasion_Constant()
	return self.active_evasion
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_agility_active:GetTexture()
	return "item_agility_boots"
end