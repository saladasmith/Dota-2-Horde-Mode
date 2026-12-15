LinkLuaModifier("modifier_item_horde_ancient_janggo", 			"items/item_horde_ancient_janggo.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_ancient_janggo_aura", 		"items/item_horde_ancient_janggo.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_ancient_janggo_active",	"items/item_horde_ancient_janggo.lua", LUA_MODIFIER_MOTION_NONE)
	
if item_horde_ancient_janggo == nil then item_horde_ancient_janggo = class({}) end

function item_horde_ancient_janggo:Precache(context)
	PrecacheResource("particle", "particles/items2_fx/mekanism.vpcf", context)
	PrecacheResource("particle", "particles/items2_fx/mekanism_recipient.vpcf", context)
end

function item_horde_ancient_janggo:GetIntrinsicModifierName()
	return "modifier_item_horde_ancient_janggo"
end

function item_horde_ancient_janggo:OnSpellStart()
	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("duration")
	EmitSoundOn("DOTA_Item.DoE.Activate", caster)

	local allies = FindUnitsInRadius( caster:GetTeam(), caster:GetOrigin(), caster, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED, 0, false )
	for _, ally in pairs(allies) do
		ally:AddNewModifier(caster, self, "modifier_item_horde_ancient_janggo_active", {duration = duration})
	end

end


if modifier_item_horde_ancient_janggo == nil then modifier_item_horde_ancient_janggo = class({}) end

function modifier_item_horde_ancient_janggo:IsHidden() 			return true end
function modifier_item_horde_ancient_janggo:IsPurgable() 		return false end
function modifier_item_horde_ancient_janggo:RemoveOnDeath() 	return false end
function modifier_item_horde_ancient_janggo:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_horde_ancient_janggo:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.ability = self:GetAbility()
	self.bonus_str = self.ability:GetSpecialValueFor("bonus_str")
	self.bonus_int = self.ability:GetSpecialValueFor("bonus_int")
	self.radius = self.ability:GetSpecialValueFor("radius")
end

function modifier_item_horde_ancient_janggo:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS
	}
end

function modifier_item_horde_ancient_janggo:GetModifierBonusStats_Intellect()
	return self.bonus_int
end

function modifier_item_horde_ancient_janggo:GetModifierBonusStats_Strength()
	return self.bonus_str
end


function modifier_item_horde_ancient_janggo:IsAura() 					return true end
function modifier_item_horde_ancient_janggo:IsAuraActiveOnDeath()		return false end
function modifier_item_horde_ancient_janggo:GetAuraRadius()				return self.radius end
function modifier_item_horde_ancient_janggo:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_item_horde_ancient_janggo:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_horde_ancient_janggo:GetAuraSearchType()			return DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING - DOTA_UNIT_TARGET_OTHER end
function modifier_item_horde_ancient_janggo:GetModifierAura()			return "modifier_item_horde_ancient_janggo_aura" end


------------------------------------------------------------------------------------------------------------------------
modifier_item_horde_ancient_janggo_aura = class({})

function modifier_item_horde_ancient_janggo_aura:IsHidden() 		return false end
function modifier_item_horde_ancient_janggo_aura:IsPurgable() 		return false end
function modifier_item_horde_ancient_janggo_aura:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_ancient_janggo_aura:GetTexture()
	return "item_ancient_janggo"
end

function modifier_item_horde_ancient_janggo_aura:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.ability = self:GetAbility()
    self.aura_movement_speed = self.ability:GetSpecialValueFor("aura_movement_speed")
end


function modifier_item_horde_ancient_janggo_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
	}
end

function modifier_item_horde_ancient_janggo_aura:GetModifierMoveSpeedBonus_Constant()
	return self.aura_movement_speed
end


------------------------------------------------------------------------------------------------------------------------
modifier_item_horde_ancient_janggo_active = class({})

function modifier_item_horde_ancient_janggo_active:IsHidden() 			return false end
function modifier_item_horde_ancient_janggo_active:IsPurgable() 		return false end
function modifier_item_horde_ancient_janggo_active:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_ancient_janggo_active:GetTexture()
	return "item_ancient_janggo"
end

function modifier_item_horde_ancient_janggo_active:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.ability = self:GetAbility()
	self.bonus_attack_speed_pct = self.ability:GetSpecialValueFor("bonus_attack_speed_pct")
    self.bonus_movement_speed_pct = self.ability:GetSpecialValueFor("bonus_movement_speed_pct")
end


function modifier_item_horde_ancient_janggo_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end


function modifier_item_horde_ancient_janggo_active:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed_pct
end

function modifier_item_horde_ancient_janggo_active:GetModifierMoveSpeedBonus_Percentage()
	return self.bonus_movement_speed_pct
end

function modifier_item_horde_ancient_janggo_active:GetEffectName()
	return "particles/items_fx/drum_of_endurance_buff.vpcf"
end

function modifier_item_horde_ancient_janggo_active:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end