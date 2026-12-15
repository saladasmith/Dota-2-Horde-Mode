LinkLuaModifier( "modifier_item_horde_seer_stone", 			"items/item_horde_seer_stone.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_seer_stone_thinker", 	"items/item_horde_seer_stone.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_seer_stone_debuff", 	"items/item_horde_seer_stone.lua", LUA_MODIFIER_MOTION_NONE )

-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_horde_seer_stone == nil then item_horde_seer_stone = class({}) end


function item_horde_seer_stone:GetIntrinsicModifierName()
	return "modifier_item_horde_seer_stone" 
end

function item_horde_seer_stone:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end


function item_horde_seer_stone:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local iRadius = self:GetSpecialValueFor("radius")
	local flDuration = self:GetSpecialValueFor("duration")
	AddFOWViewer(hCaster:GetTeamNumber(), vPosition, iRadius, flDuration, false)
	local nSeerStoneFX = ParticleManager:CreateParticle("particles/items4_fx/seer_stone.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nSeerStoneFX, 0, vPosition)
	ParticleManager:SetParticleControl(nSeerStoneFX, 1, Vector(flDuration, iRadius, 0))
	ParticleManager:ReleaseParticleIndex(nSeerStoneFX)

	EmitSoundOnLocationWithCaster(vPosition, "Item.SeerStone", hCaster)

	CreateModifierThinker(hCaster, self, "modifier_item_horde_seer_stone_thinker", {duration = flDuration}, vPosition, hCaster:GetTeamNumber(), false)
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_seer_stone == nil then modifier_item_horde_seer_stone = class({}) end

function modifier_item_horde_seer_stone:IsHidden()			return true end
function modifier_item_horde_seer_stone:IsPurgable()		return false end
function modifier_item_horde_seer_stone:RemoveOnDeath()		return false end
function modifier_item_horde_seer_stone:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end


function modifier_item_horde_seer_stone:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_BONUS_DAY_VISION,
		MODIFIER_PROPERTY_BONUS_NIGHT_VISION,
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
	}
end 

function modifier_item_horde_seer_stone:GetBonusDayVision()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("vision_bonus")
	end 
end

function modifier_item_horde_seer_stone:GetBonusNightVision()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("vision_bonus")
	end 
end 

function modifier_item_horde_seer_stone:GetModifierCastRangeBonusStacking()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("cast_range_bonus")
	end
end

function modifier_item_horde_seer_stone:GetModifierConstantManaRegen()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("mana_regen")
	end
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_seer_stone_thinker == nil then modifier_item_horde_seer_stone_thinker = class({}) end

function modifier_item_horde_seer_stone_thinker:IsHidden()					return true end

function modifier_item_horde_seer_stone_thinker:OnCreated(kv)
	self.iRadius = self:GetAbility():GetSpecialValueFor("radius")
end

function modifier_item_horde_seer_stone_thinker:IsAura()                      return true end
function modifier_item_horde_seer_stone_thinker:IsAuraActiveOnDeath()         return false end

function modifier_item_horde_seer_stone_thinker:GetAuraRadius()               return self.iRadius end
function modifier_item_horde_seer_stone_thinker:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE end
function modifier_item_horde_seer_stone_thinker:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_item_horde_seer_stone_thinker:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_item_horde_seer_stone_thinker:GetModifierAura()             return "modifier_item_horde_seer_stone_debuff" end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_seer_stone_debuff == nil then modifier_item_horde_seer_stone_debuff = class({}) end

function modifier_item_horde_seer_stone_debuff:IsHidden()			return false end
function modifier_item_horde_seer_stone_debuff:IsPurgable()			return false end
function modifier_item_horde_seer_stone_debuff:RemoveOnDeath()		return true end
function modifier_item_horde_seer_stone_debuff:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_seer_stone_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end 

function modifier_item_horde_seer_stone_debuff:GetModifierMoveSpeedBonus_Percentage()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("slow_pct")
	end 
end