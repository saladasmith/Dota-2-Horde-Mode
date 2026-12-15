--LinkLuaModifier("modifier_creature_stupor", "units/modifiers/creature_stupor", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_creature_stupor_debuff", "units/modifiers/creature_stupor", LUA_MODIFIER_MOTION_NONE)

creature_stupor = creature_stupor or class({})
modifier_creature_stupor = modifier_creature_stupor or class({})
modifier_creature_stupor_debuff = modifier_creature_stupor_debuff or class({})

function creature_stupor:GetIntrinsicModifierName()
    return "modifier_creature_stupor"
end

function modifier_creature_stupor:IsPurgable()          
    return false 
end

function modifier_creature_stupor:IsPermanent()         
    return false 
end

function modifier_creature_stupor:IsHidden()         
    return true
end

function modifier_creature_stupor:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
    local effect = "particles/modifiers/creature_stupor.vpcf"
    local rad = self:GetParent():GetModelRadius()
    self.pfx = ParticleManager:CreateParticle( effect, PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( self.pfx, 1, Vector( rad, 1, 1 ) )
    self:AddParticle(self.pfx, false, false, -1, false, false)    
end

function modifier_creature_stupor:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_stupor:AddCustomTransmitterData( )
    return
    {
        radius = self.radius
    }
end

function modifier_creature_stupor:HandleCustomTransmitterData( data )
    self.radius = data.radius
end

function modifier_creature_stupor:OnDestroy()
    if not IsServer() then return end
    if not self.pfx then return end
    ParticleManager:DestroyParticle(self.pfx, true)
    ParticleManager:ReleaseParticleIndex(self.pfx)
end



function modifier_creature_stupor:IsAura()                      return true end
function modifier_creature_stupor:IsAuraActiveOnDeath()         return false end

function modifier_creature_stupor:GetAuraRadius()               return self.radius or 800 end
function modifier_creature_stupor:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_creature_stupor:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_creature_stupor:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_creature_stupor:GetModifierAura()             return "modifier_creature_stupor_debuff" end


function modifier_creature_stupor_debuff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_creature_stupor_debuff:OnCreated(table)
    if not IsServer() then return end
    self.mana = self:GetAbility():GetSpecialValueFor("mana_regen_penalty")
    self.spell_amp = self:GetAbility():GetSpecialValueFor("spell_amp_penalty")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_stupor_debuff:OnRefresh()
    if not IsServer() then return end
    self.mana = self:GetAbility():GetSpecialValueFor("mana_regen_penalty")
    self.spell_amp = self:GetAbility():GetSpecialValueFor("spell_amp_penalty")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_stupor_debuff:AddCustomTransmitterData( )
    return
    {
        mana = self.mana,
        spell_amp = self.spell_amp
    }
end

function modifier_creature_stupor_debuff:HandleCustomTransmitterData( data )
    self.mana = data.mana
    self.spell_amp = data.spell_amp
end

function modifier_creature_stupor_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MANA_REGEN_TOTAL_PERCENTAGE,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
    }
end

function modifier_creature_stupor_debuff:GetModifierTotalPercentageManaRegen()
    return -self.mana
end

function modifier_creature_stupor_debuff:GetModifierSpellAmplify_Percentage()
    return -self.spell_amp
end

function modifier_creature_stupor_debuff:GetTexture()
    return "creature_stupor"
end