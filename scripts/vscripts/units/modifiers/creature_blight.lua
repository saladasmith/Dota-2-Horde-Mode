--LinkLuaModifier("modifier_creature_blight", "units/modifiers/creature_blight", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_creature_blight_debuff", "units/modifiers/creature_blight", LUA_MODIFIER_MOTION_NONE)

creature_blight = creature_blight or class({})
modifier_creature_blight = modifier_creature_blight or class({})
modifier_creature_blight_debuff = modifier_creature_blight_debuff or class({})

function creature_blight:GetIntrinsicModifierName()
    return "modifier_creature_blight"
end

function modifier_creature_blight:IsPurgable()          
    return false 
end

function modifier_creature_blight:IsPermanent()         
    return false 
end

function modifier_creature_blight:IsHidden()         
    return true
end

function modifier_creature_blight:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_blight:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_blight:AddCustomTransmitterData( )
    return
    {
        radius = self.radius,
    }
end

function modifier_creature_blight:HandleCustomTransmitterData( data )
    self.radius = data.radius
end


function modifier_creature_blight:IsAura()                      return true end
function modifier_creature_blight:IsAuraActiveOnDeath()         return false end

function modifier_creature_blight:GetAuraRadius()               return self.radius or 800 end
function modifier_creature_blight:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_creature_blight:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_creature_blight:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_creature_blight:GetModifierAura()             return "modifier_creature_blight_debuff" end


function modifier_creature_blight:GetEffectName()
    return "particles/modifiers/creature_blight.vpcf"
end

function modifier_creature_blight:StatusEffectPriority()
    return 10
end


function modifier_creature_blight_debuff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_creature_blight_debuff:OnCreated()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.damage_pct = self.ability:GetSpecialValueFor("health_drain")
    self.tick_rate  = self.ability:GetSpecialValueFor("tick_rate")
    self.degen = self.ability:GetSpecialValueFor("heal_reduce_pct")
    self:StartIntervalThink(self.tick_rate)
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_blight_debuff:OnRefresh()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.damage_pct = self.ability:GetSpecialValueFor("health_drain")
    self.tick_rate  = self.ability:GetSpecialValueFor("tick_rate")
    self.degen = self.ability:GetSpecialValueFor("heal_reduce_pct")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_blight_debuff:AddCustomTransmitterData( )
    return
    {
        damage_pct = self.damage_pct,
        tick_rate = self.tick_rate,
        degen = self.degen
    }
end

function modifier_creature_blight_debuff:HandleCustomTransmitterData( data )
    self.damage_pct = data.damage_pct
    self.tick_rate = data.tick_rate
    self.degen = data.degen
end

function modifier_creature_blight_debuff:OnIntervalThink()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local damage = self.parent:GetMaxHealth() * (self.damage_pct * self.tick_rate) / 100
    
    ApplyDamage({attacker = caster, victim = self.parent, ability = self.ability, damage = damage, damage_type = DAMAGE_TYPE_PURE, damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION})
end

function modifier_creature_blight_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_TOOLTIP,
    }
end

function modifier_creature_blight_debuff:GetModifierHPRegenAmplify_Percentage()
	return -self.degen
end

function modifier_creature_blight_debuff:OnTooltip()
    return self.damage_pct
end

function modifier_creature_blight_debuff:GetTexture()
    return "undying_decay"
end