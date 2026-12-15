modifier_bane_weaken_lua = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_bane_weaken_lua:IsHidden()
	return false
end

function modifier_bane_weaken_lua:IsDebuff()
	return true
end

function modifier_bane_weaken_lua:IsStunDebuff()
	return false
end

function modifier_bane_weaken_lua:IsPurgable()
	return true
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_bane_weaken_lua:OnCreated( kv )

end

function modifier_bane_weaken_lua:OnRefresh( kv )

end

function modifier_bane_weaken_lua:OnDestroy( kv )

end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_bane_weaken_lua:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_MISS_PERCENTAGE,
	}
	return funcs
end


function modifier_bane_weaken_lua:GetModifierPreAttack_BonusDamage()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("damage_reduction") * -1
	end
end

function modifier_bane_weaken_lua:GetModifierAttackSpeedBonus_Constant()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("attack_speed_slow") * -1
	end
end

function modifier_bane_weaken_lua:GetModifierMiss_Percentage()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("miss_chance")
	end
end

--------------------------------------------------------------------------------
-- Graphics & Animations
function modifier_bane_weaken_lua:GetEffectName()
	return "particles/units/heroes/hero_bane/bane_fiends_grip_drip.vpcf"
end

function modifier_bane_weaken_lua:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end