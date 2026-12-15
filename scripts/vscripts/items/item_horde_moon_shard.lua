LinkLuaModifier( "modifier_item_horde_moon_shard", 				"items/item_horde_moon_shard", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_moon_shard_permanent", 	"items/item_horde_moon_shard", LUA_MODIFIER_MOTION_NONE )

-----------------------------------------------------------------------------------------------------------

if item_horde_moon_shard == nil then item_horde_moon_shard = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_horde_moon_shard:GetIntrinsicModifierName()
	return "modifier_item_horde_moon_shard" 
end

-----------------------------------------------------------------------------------------------------------

function item_horde_moon_shard:CastFilterResultTarget(hTarget)
	if self:GetCaster():HasModifier("modifier_arc_warden_tempest_double") then
		return UF_FAIL_CUSTOM
	elseif hTarget:HasModifier("modifier_arc_warden_tempest_double") then
		return UF_FAIL_NOT_PLAYER_CONTROLLED
	end
	local nResult = UnitFilter( hTarget, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_CREEP_HERO + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_NOT_SUMMONED, self:GetCaster():GetTeamNumber() )
	
	return nResult
end

-----------------------------------------------------------------------------------------------------------

function item_horde_moon_shard:GetCustomCastErrorTarget(hTarget)
	return "#dota_hud_error_tempest_double_moon_shard"
end

-----------------------------------------------------------------------------------------------------------

function item_horde_moon_shard:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local mod = target:FindModifierByName("modifier_item_horde_moon_shard_permanent")

	if mod ~= nil then
		mod:IncrementStackCount()
	else
		local permanent_modifier = target:AddNewModifier(caster, self, "modifier_item_horde_moon_shard_permanent", {})
		permanent_modifier:SetStackCount(1)
	end

	EmitSoundOn("Item.MoonShard.Consume", target)
	self:SpendCharge(FrameTime())
end

-----------------------------------------------------------------------------------------------------------


if modifier_item_horde_moon_shard == nil then modifier_item_horde_moon_shard = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard:IsHidden()		return true end
function modifier_item_horde_moon_shard:IsPurgable()	return false end
function modifier_item_horde_moon_shard:RemoveOnDeath()	return false end
function modifier_item_horde_moon_shard:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard:OnCreated()
	self.bonus_attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
	self.bonus_night_vision = self:GetAbility():GetSpecialValueFor("bonus_night_vision")
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BONUS_NIGHT_VISION
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard:GetBonusNightVision()
	return self.bonus_night_vision
end

----------------------------------------------------------------------------------------------------

if modifier_item_horde_moon_shard_permanent == nil then modifier_item_horde_moon_shard_permanent = class({}) end

function modifier_item_horde_moon_shard_permanent:IsPermanent()				return true end
function modifier_item_horde_moon_shard_permanent:RemoveOnDeath()			return false end
function modifier_item_horde_moon_shard_permanent:IsPurgable()				return false end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard_permanent:OnCreated()
	self.consumed_bonus = 60 --self:GetAbility():GetSpecialValueFor("consumed_bonus") hardcode to make it easier for tempest handling
	self.consumed_bonus_night_vision = 100 --self:GetAbility():GetSpecialValueFor("consumed_bonus_night_vision")

	if not IsServer() then return end
	local hParent = self:GetParent()

	if hParent:IsIllusion() or hParent:IsTempestDouble() then
		local hOwner = PlayerResource:GetSelectedHeroEntity(hParent:GetPlayerOwnerID())
		if hOwner and hOwner:HasModifier("modifier_item_horde_moon_shard_permanent") then
			self:SetStackCount(hOwner:GetModifierStackCount("modifier_item_horde_moon_shard_permanent", hOwner))
		end
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard_permanent:OnRefresh()
    if IsServer() then
        local parent = self:GetParent()
        if parent:IsTempestDouble() then
            local hOwner = PlayerResource:GetSelectedHeroEntity(parent:GetPlayerOwnerID())
            if hOwner and hOwner:HasModifier("modifier_item_horde_moon_shard_permanent") then
				self:SetStackCount(hOwner:FindModifierByName("modifier_item_horde_moon_shard_permanent"):GetStackCount())
			end
        end
    end
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard_permanent:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BONUS_NIGHT_VISION,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard_permanent:GetModifierAttackSpeedBonus_Constant()
	return self.consumed_bonus * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard_permanent:GetBonusNightVision()
	return self.consumed_bonus_night_vision * self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard_permanent:OnTooltip()
	return self:GetStackCount()
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_moon_shard_permanent:GetTexture()	
	return "item_moon_shard"
end