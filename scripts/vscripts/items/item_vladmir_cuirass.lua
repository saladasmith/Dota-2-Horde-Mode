item_vladmir_cuirass = class({})
LinkLuaModifier( "modifier_item_vladmir_cuirass", 			"items/item_vladmir_cuirass", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_vladmir_cuirass_buff", 		"items/item_vladmir_cuirass", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_vladmir_cuirass_debuff", 	"items/item_vladmir_cuirass", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------


function item_vladmir_cuirass:GetIntrinsicModifierName()
	return "modifier_item_vladmir_cuirass"	
end

--------------------------------------------------------------------------------

modifier_item_vladmir_cuirass = class({})

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass:IsHidden() 		return true end
function modifier_item_vladmir_cuirass:IsPurgable()		return false end
function modifier_item_vladmir_cuirass:RemoveOnDeath()	return false end
function modifier_item_vladmir_cuirass:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass:OnCreated( kv )
	if not self:GetAbility() then self:Destroy() return end
	
	local hAbility = self:GetAbility()
	self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_as")
	self.nArmor = hAbility:GetSpecialValueFor("bonus_armor")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass:IsAura()                      return true end
function modifier_item_vladmir_cuirass:IsAuraActiveOnDeath()         return false end
function modifier_item_vladmir_cuirass:GetAuraRadius()               return self.nRadius end
function modifier_item_vladmir_cuirass:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_item_vladmir_cuirass:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_BOTH end
function modifier_item_vladmir_cuirass:GetAuraSearchType()           return DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_OTHER end
function modifier_item_vladmir_cuirass:GetModifierAura()             return self.sAuraModifier end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass:GetAuraEntityReject(hEntity)
	self.sAuraModifier = hEntity:GetTeamNumber() == self:GetCaster():GetTeamNumber() and "modifier_item_vladmir_cuirass_buff" or "modifier_item_vladmir_cuirass_debuff"

	return false
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

--------------------------------------------------------------------------------

modifier_item_vladmir_cuirass_buff = class({})

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end
function modifier_item_vladmir_cuirass_buff:GetTexture() 		return "item_vladmir_2" end
function modifier_item_vladmir_cuirass_buff:IsPurgable()		return false end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:OnCreated( kv )
	if not self:GetAbility() then self:Destroy() return end
	
	local hAbility = self:GetAbility()
	self.nAuraAttackSpeed = hAbility:GetSpecialValueFor("aura_as")
	self.nAuraArmor = hAbility:GetSpecialValueFor( "aura_armor" )
	self.nAuraDamage = hAbility:GetSpecialValueFor("aura_damage")
	self.nAuraLifesteal = hAbility:GetSpecialValueFor("aura_lifesteal")
	self.flAuraManaRegen = hAbility:GetSpecialValueFor("aura_mana_regen")
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:OnTooltip()
	return self.nAuraLifesteal
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:GetModifierAttackSpeedBonus_Constant()
	return self.nAuraAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:GetModifierPhysicalArmorBonus()
	return self.nAuraArmor
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:GetModifierConstantManaRegen()
	return self.flAuraManaRegen
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:GetModifierBaseDamageOutgoing_Percentage()
	return self.nAuraDamage
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_buff:OnAttackLanded( params )
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.target
	local flDamage = params.damage
	local nCategory = params.damage_category
	local hAbility = self:GetAbility()

	if not self:GetAuraOwner() then self:Destroy() end

	if hAttacker ~= self:GetParent() or not hTarget or hAttacker == hTarget or not hAbility then
		return 0
	end

	if hAttacker:IsBuilding() or hAttacker:IsOther() or nCategory ~= DOTA_DAMAGE_CATEGORY_ATTACK then
		return 0
	end

	if hTarget:IsBuilding() or hTarget:IsOther() then
		return 0
	end

	hAttacker:HealWithParams(flDamage * self.nAuraLifesteal / 100, hAbility, true, true, self:GetCaster(), false)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker))
end

--------------------------------------------------------------------------------

modifier_item_vladmir_cuirass_debuff = class({})

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_debuff:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end
function modifier_item_vladmir_cuirass_debuff:GetTexture()		return "item_vladmir_2" end
function modifier_item_vladmir_cuirass_debuff:IsPurgable()		return false end
--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_debuff:OnCreated( kv )
	if not self:GetAbility() then self:Destroy() return end
	local hAbility = self:GetAbility()

	self.nAuraArmor = hAbility:GetSpecialValueFor( "aura_armor" )
	self.nAuraDamage_enemy = hAbility:GetSpecialValueFor("aura_damage_enemy")
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE
	}
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_debuff:GetModifierPhysicalArmorBonus()
	return -self.nAuraArmor
end

--------------------------------------------------------------------------------

function modifier_item_vladmir_cuirass_debuff:GetModifierBaseDamageOutgoing_Percentage()
	return -self.nAuraDamage_enemy
end
