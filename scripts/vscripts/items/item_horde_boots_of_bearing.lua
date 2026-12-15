LinkLuaModifier("modifier_item_horde_boots_of_bearing", 			"items/item_horde_boots_of_bearing.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_boots_of_bearing_aura", 		"items/item_horde_boots_of_bearing.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_boots_of_bearing_active",		"items/item_horde_boots_of_bearing.lua", LUA_MODIFIER_MOTION_NONE)
------------------------------------------------------------------------------------------------------------------------

if item_horde_boots_of_bearing == nil then item_horde_boots_of_bearing = class({}) end

--------------------------------------------------------------------------------

function item_horde_boots_of_bearing:Precache(context)
	PrecacheResource("particle", "particles/items2_fx/mekanism.vpcf", context)
	PrecacheResource("particle", "particles/items2_fx/mekanism_recipient.vpcf", context)
end

--------------------------------------------------------------------------------

function item_horde_boots_of_bearing:GetIntrinsicModifierName()
	return "modifier_item_horde_boots_of_bearing"
end

--------------------------------------------------------------------------------

function item_horde_boots_of_bearing:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")

	EmitSoundOn("DOTA_Item.DoE.Activate", hCaster)

	local hAllies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetOrigin(), hCaster, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED, FIND_ANY_ORDER, false)
	for _, hAlly in pairs(hAllies) do
		hAlly:AddNewModifier(hCaster, self, "modifier_item_horde_boots_of_bearing_active", {duration = flDuration})
	end
end

--------------------------------------------------------------------------------

if modifier_item_horde_boots_of_bearing == nil then modifier_item_horde_boots_of_bearing = class({}) end

function modifier_item_horde_boots_of_bearing:IsHidden() 		return true end
function modifier_item_horde_boots_of_bearing:IsPurgable() 		return false end
function modifier_item_horde_boots_of_bearing:RemoveOnDeath() 	return false end
function modifier_item_horde_boots_of_bearing:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing:OnCreated()
	local hAbility = self:GetAbility()

	self.nStrength = hAbility:GetSpecialValueFor("bonus_str")
	self.nIntellect = hAbility:GetSpecialValueFor("bonus_int")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.nHealthRegen = hAbility:GetSpecialValueFor("bonus_health_regen")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE
	}

	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing:GetModifierBonusStats_Intellect()
	return self.nIntellect
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing:GetModifierBonusStats_Strength()
	return self.nStrength
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing:GetModifierConstantHealthRegen()
	return self.nHealthRegen
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing:GetModifierMoveSpeedBonus_Special_Boots()
	return self.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing:IsAura() 					return true end
function modifier_item_horde_boots_of_bearing:IsAuraActiveOnDeath()		return false end
function modifier_item_horde_boots_of_bearing:GetAuraRadius()			return self.nRadius end
function modifier_item_horde_boots_of_bearing:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_item_horde_boots_of_bearing:GetAuraSearchTeam()		return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_horde_boots_of_bearing:GetAuraSearchType()		return DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING - DOTA_UNIT_TARGET_OTHER end
function modifier_item_horde_boots_of_bearing:GetModifierAura()			return "modifier_item_horde_boots_of_bearing_aura" end

------------------------------------------------------------------------------------------------------------------------

modifier_item_horde_boots_of_bearing_aura = class({})

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_aura:IsPurgable() 	return false end
function modifier_item_horde_boots_of_bearing_aura:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_aura:OnCreated()
	local hAbility = self:GetAbility()

    self.nMoveSpeed = hAbility:GetSpecialValueFor("aura_movement_speed")
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_aura:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT}
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_aura:GetModifierMoveSpeedBonus_Constant()
	return self.nMoveSpeed
end

------------------------------------------------------------------------------------------------------------------------

modifier_item_horde_boots_of_bearing_active = class({})

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:IsPurgable() 		return false end
function modifier_item_horde_boots_of_bearing_active:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:OnCreated()
	local hAbility = self:GetAbility()

	self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed_pct")
    self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_movement_speed_pct")
    self.flNoSlowDuration = hAbility:GetSpecialValueFor("bonus_ms_duration")
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}

	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:CheckState()
	if self:GetElapsedTime() <= self.flNoSlowDuration then
		return {[MODIFIER_STATE_UNSLOWABLE] = true}
	else
		return {}
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:OnTooltip()
	return self.flNoSlowDuration
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:GetEffectName()
	return "particles/items_fx/drum_of_endurance_buff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_item_horde_boots_of_bearing_active:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end