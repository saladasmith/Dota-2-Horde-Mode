modifier_huskar_life_break_lua_debuff = class({})

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_debuff:IsPurgable() return true end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_debuff:OnCreated( kv )
    self.move_slow = self:GetAbility():GetSpecialValueFor( "movespeed" )
    self.attack_slow = self:GetAbility():GetSpecialValueFor( "attack_speed" )
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self.move_slow
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_debuff:GetModifierAttackSpeedBonus_Constant()
    return self.attack_slow
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_debuff:GetStatusEffectName()
    return "particles/status_fx/status_effect_huskar_lifebreak.vpcf"
end