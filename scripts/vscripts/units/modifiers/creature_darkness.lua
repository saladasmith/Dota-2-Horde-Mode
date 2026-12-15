--LinkLuaModifier("modifier_creature_darkness", "units/modifiers/creature_darkness", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_creature_darkness_debuff", "units/modifiers/creature_darkness", LUA_MODIFIER_MOTION_NONE)

creature_darkness = creature_darkness or class({})
modifier_creature_darkness = modifier_creature_darkness or class({})
modifier_creature_darkness_debuff = modifier_creature_darkness_debuff or class({})

function creature_darkness:GetIntrinsicModifierName()
    return "modifier_creature_darkness"
end

function modifier_creature_darkness:IsPurgable()          
    return false 
end

function modifier_creature_darkness:IsPermanent()         
    return false 
end

function modifier_creature_darkness:IsHidden()         
    return true
end

function modifier_creature_darkness:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_darkness:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_darkness:AddCustomTransmitterData( )
    return
    {
        radius = self.radius
    }
end

function modifier_creature_darkness:HandleCustomTransmitterData( data )
    self.radius = data.radius
end

function modifier_creature_darkness:IsAura()                      return true end
function modifier_creature_darkness:IsAuraActiveOnDeath()         return false end

function modifier_creature_darkness:GetAuraRadius()               return self.radius or 800 end
function modifier_creature_darkness:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_creature_darkness:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_creature_darkness:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_creature_darkness:GetModifierAura()             return "modifier_creature_darkness_debuff" end


function modifier_creature_darkness:GetEffectName()
    return "particles/modifiers/creature_darkness.vpcf"
end

function modifier_creature_darkness:StatusEffectPriority()
    return 10
end

function modifier_creature_darkness_debuff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_creature_darkness_debuff:OnCreated(table)
    if not IsServer() then return end
    self.ability = self:GetAbility()
    self.day_vision = self.ability:GetSpecialValueFor("vision_penalty_day")
    self.night_vision = self.ability:GetSpecialValueFor("vision_penalty_night")
    self.miss_chance = self.ability:GetSpecialValueFor("miss_chance")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_darkness_debuff:OnRefresh()
    if not IsServer() then return end
    self.day_vision = self.ability:GetSpecialValueFor("vision_penalty_day")
    self.night_vision = self.ability:GetSpecialValueFor("vision_penalty_night")
    self.miss_chance = self.ability:GetSpecialValueFor("miss_chance")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_darkness_debuff:AddCustomTransmitterData( )
    return
    {
        day_vision = self.day_vision,
        night_vision = self.night_vision,
        miss_chance = self.miss_chance,
    }
end

function modifier_creature_darkness_debuff:HandleCustomTransmitterData( data )
    self.day_vision = data.day_vision
    self.night_vision = data.night_vision
    self.miss_chance = data.miss_chance
end


function modifier_creature_darkness_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BONUS_DAY_VISION,
        MODIFIER_PROPERTY_BONUS_NIGHT_VISION,
        MODIFIER_PROPERTY_MISS_PERCENTAGE
    }
end

function modifier_creature_darkness_debuff:GetBonusDayVision()
    return -self.day_vision
end

function modifier_creature_darkness_debuff:GetBonusNightVision()
    return -self.night_vision
end

function modifier_creature_darkness_debuff:GetModifierMiss_Percentage()
    return self.miss_chance
end

function modifier_creature_darkness_debuff:GetTexture()
    return "night_stalker_darkness"
end