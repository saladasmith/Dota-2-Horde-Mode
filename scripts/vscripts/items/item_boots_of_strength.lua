-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_boots_of_strength == nil then item_boots_of_strength = class({}) end

--------------------------------------------------------------------------------

LinkLuaModifier( "modifier_item_boots_of_strength", "items/item_boots_of_strength.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_boots_of_strength_active", "items/item_boots_of_strength.lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function item_boots_of_strength:GetIntrinsicModifierName()
	return "modifier_item_boots_of_strength" 
end

--------------------------------------------------------------------------------

function item_boots_of_strength:OnSpellStart()
	local duration = self:GetSpecialValueFor("active_duration")
	local caster = self:GetCaster()
	caster:AddNewModifier(caster, self, "modifier_item_boots_of_strength_active", {duration = duration})
	EmitSoundOn("StrengthBoots.Active", caster)
end

--------------------------------------------------------------------------------

if modifier_item_boots_of_strength == nil then modifier_item_boots_of_strength = class({}) end

--------------------------------------------------------------------------------


function modifier_item_boots_of_strength:IsHidden()			return true end
function modifier_item_boots_of_strength:IsPurgable()		return false end
function modifier_item_boots_of_strength:RemoveOnDeath()	return false end
function modifier_item_boots_of_strength:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:OnCreated()
	local hAbility = self:GetAbility()

	self.bonus_movement_speed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.bonus_agility = hAbility:GetSpecialValueFor("bonus_agility")
	self.bonus_strength = hAbility:GetSpecialValueFor("bonus_strength")
	self.bonus_intellect = hAbility:GetSpecialValueFor("bonus_intellect")
	self.bonus_attack_speed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.bonus_hp_regen = hAbility:GetSpecialValueFor("bonus_hp_regen")
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
	}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:GetModifierConstantHealthRegen()
	return self.bonus_hp_regen
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:GetModifierBonusStats_Agility()
	return self.bonus_agility
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:GetModifierBonusStats_Intellect()
	return self.bonus_intellect
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

--------------------------------------------------------------------------------

if modifier_item_boots_of_strength_active == nil then modifier_item_boots_of_strength_active = class({}) end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:IsHidden()			return false end
function modifier_item_boots_of_strength_active:IsPurgable()		return false end
function modifier_item_boots_of_strength_active:RemoveOnDeath()		return true end
function modifier_item_boots_of_strength_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nBonusStrength = hAbility:GetSpecialValueFor("active_strength")
	self.nBonusRegenPct = hAbility:GetSpecialValueFor("active_regen")
	self.nStatusResist = hAbility:GetSpecialValueFor("active_stat_resist")

	if not IsServer() then return end

	local nActiveFX = ParticleManager:CreateParticle("particles/items/strength_boots/strength_boots.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
    ParticleManager:SetParticleControl(nActiveFX, 1, Vector(hParent:GetModelRadius(), 1, 1))
    self:AddParticle(nActiveFX, false, false, -1, false, false)    

	self.nHealTicks = 0
	self:StartIntervalThink(0.05)    
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:OnIntervalThink()
	if IsServer() then
		if not self:GetParent() or not self:GetParent():IsAlive() then
			return 0
		end
		
		self:GetParent():Heal(( self.nBonusStrength * 20 ) * 0.05, self:GetAbility())
		self.nHealTicks = self.nHealTicks + 1

		if self.nHealTicks >= 20 then
			self:StartIntervalThink( -1 )
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING
	}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:GetModifierBonusStats_Strength()
	return self.nBonusStrength
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:GetModifierHealthRegenPercentage()
	return self.nBonusRegenPct
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:GetModifierStatusResistanceStacking()
	return self.nStatusResist
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_strength_active:GetTexture()
	return "item_strength_boots"
end
