-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_horde_sheepstick == nil then item_horde_sheepstick = class({}) end
LinkLuaModifier( "modifier_item_horde_sheepstick", 		"items/item_horde_sheepstick.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_sheepstick_hex", 	"items/item_horde_sheepstick.lua", LUA_MODIFIER_MOTION_NONE )


function item_horde_sheepstick:GetIntrinsicModifierName()
	return "modifier_item_horde_sheepstick" 
end

function item_horde_sheepstick:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

function item_horde_sheepstick:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("sheep_duration")
	local iRadius = self:GetSpecialValueFor("radius")

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, self, "modifier_item_horde_sheepstick_hex", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
	end

	EmitSoundOn("DOTA_Item.Sheepstick.Activate", hTarget)

end


if modifier_item_horde_sheepstick == nil then modifier_item_horde_sheepstick = class({}) end

function modifier_item_horde_sheepstick:IsHidden()		return true end
function modifier_item_horde_sheepstick:IsPurgable()	return false end
function modifier_item_horde_sheepstick:RemoveOnDeath()	return false end
function modifier_item_horde_sheepstick:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_sheepstick:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.BonusInt = hAbility:GetSpecialValueFor("bonus_intellect")
	self.flManaRegen = hAbility:GetSpecialValueFor("bonus_mana_regen")
end

function modifier_item_horde_sheepstick:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
	}
end

function modifier_item_horde_sheepstick:GetModifierBonusStats_Intellect()
	return self.BonusInt
end

function modifier_item_horde_sheepstick:GetModifierConstantManaRegen()
	return self.flManaRegen
end

----------------------------------------------------------------------------------------------------
if modifier_item_horde_sheepstick_hex == nil then modifier_item_horde_sheepstick_hex = class({}) end

function modifier_item_horde_sheepstick_hex:IsDebuff()		return true end
function modifier_item_horde_sheepstick_hex:IsPurgable()	return false end
function modifier_item_horde_sheepstick_hex:RemoveOnDeath()	return true end
function modifier_item_horde_sheepstick_hex:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_horde_sheepstick_hex:GetTexture()	
	return "item_sheepstick"
end


function modifier_item_horde_sheepstick_hex:OnCreated(kv)
	self.flSpeed = self:GetAbility():GetSpecialValueFor("sheep_movement_speed")

	if IsServer() then
		local hParent = self:GetParent()
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/item_sheepstick.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent))
		EmitSoundOn("DOTA_Item.Sheepstick.Activate", hParent)

		if hParent:IsIllusion() then
			hParent:Kill(self:GetAbility(), self:GetCaster())
		end
	end
end


function modifier_item_horde_sheepstick_hex:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
		MODIFIER_PROPERTY_MODEL_CHANGE,
	}
	return funcs
end

function modifier_item_horde_sheepstick_hex:CheckState()
	local state = {
		[MODIFIER_STATE_HEXED] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_MUTED] = true,
	}

	return state
end

function modifier_item_horde_sheepstick_hex:GetModifierMoveSpeedOverride()
	return self.flSpeed
end
function modifier_item_horde_sheepstick_hex:GetModifierModelChange()
	return "models/props_gameplay/pig.vmdl"
end