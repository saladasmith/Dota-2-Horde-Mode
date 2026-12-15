--LinkLuaModifier("modifier_creature_apathy", "units/modifiers/creature_apathy", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_creature_apathy_debuff", "units/modifiers/creature_apathy", LUA_MODIFIER_MOTION_NONE)

creature_apathy = creature_apathy or class({})
modifier_creature_apathy = modifier_creature_apathy or class({})
modifier_creature_apathy_debuff = modifier_creature_apathy_debuff or class({})

function creature_apathy:GetIntrinsicModifierName()
    return "modifier_creature_apathy"
end

function modifier_creature_apathy:IsPurgable()          
    return false 
end

function modifier_creature_apathy:IsPermanent()         
    return false 
end

function modifier_creature_apathy:IsHidden()         
    return true
end

function modifier_creature_apathy:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_apathy:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_apathy:AddCustomTransmitterData( )
    return
    {
        radius = self.radius,
    }
end

function modifier_creature_apathy:HandleCustomTransmitterData( data )
    self.radius = data.radius
end


function modifier_creature_apathy:IsAura()                      return true end
function modifier_creature_apathy:IsAuraActiveOnDeath()         return false end

function modifier_creature_apathy:GetAuraRadius()               return self.radius or 800 end
function modifier_creature_apathy:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_creature_apathy:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_creature_apathy:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_creature_apathy:GetModifierAura()             return "modifier_creature_apathy_debuff" end


function modifier_creature_apathy:GetEffectName()
    return "particles/modifiers/creature_apathy.vpcf"
end

function modifier_creature_apathy:StatusEffectPriority()
    return 10
end

function modifier_creature_apathy_debuff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_creature_apathy_debuff:OnCreated(table)
    if not IsServer() then return end
    self.ability = self:GetAbility()
    self.move_speed = self.ability:GetSpecialValueFor("movespeed_penalty_pct")
    self.attack_speed = self.ability:GetSpecialValueFor("attackspeed_penalty_pct")
    self.turn_rate = self.ability:GetSpecialValueFor("turn_rate_penalty_pct")
    self.cast_time = self.ability:GetSpecialValueFor("cast_time_penalty_pct")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_apathy_debuff:OnRefresh()
    if not IsServer() then return end
    self.move_speed = self.ability:GetSpecialValueFor("movespeed_penalty_pct")
    self.attack_speed = self.ability:GetSpecialValueFor("attackspeed_penalty_pct")
    self.turn_rate = self.ability:GetSpecialValueFor("turn_rate_penalty_pct")
    self.cast_time = self.ability:GetSpecialValueFor("cast_time_penalty_pct")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_apathy_debuff:AddCustomTransmitterData( )
    return
    {
        move_speed = self.move_speed,
        attack_speed = self.attack_speed,
        turn_rate = self.turn_rate,
        cast_time = self.cast_time
    }
end

function modifier_creature_apathy_debuff:HandleCustomTransmitterData( data )
    self.move_speed = data.move_speed
    self.attack_speed = data.attack_speed
    self.turn_rate = data.turn_rate
    self.cast_time = data.cast_time
end



function modifier_creature_apathy_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE,
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
    }
end

function modifier_creature_apathy_debuff:GetModifierAttackSpeedBonus_Constant()
    if self.check == true then return end
    self.check = true
    local as = self:GetParent():GetAttackSpeed()
    self.check = false
    return (-self.attack_speed * as)
end

function modifier_creature_apathy_debuff:GetModifierMoveSpeedBonus_Percentage()
    return -self.move_speed
end

function modifier_creature_apathy_debuff:GetModifierTurnRate_Percentage()
    return -self.turn_rate
end

function modifier_creature_apathy_debuff:GetModifierPercentageCasttime()
    return -self.cast_time
end

function modifier_creature_apathy_debuff:GetTexture()
    return "creature_apathy"
end