--LinkLuaModifier("modifier_creature_corruption", "units/modifiers/creature_corruption", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_creature_corruption_debuff", "units/modifiers/creature_corruption", LUA_MODIFIER_MOTION_NONE)

creature_corruption = creature_corruption or class({})
modifier_creature_corruption = modifier_creature_corruption or class({})
modifier_creature_corruption_debuff = modifier_creature_corruption_debuff or class({})

function creature_corruption:GetIntrinsicModifierName()
    return "modifier_creature_corruption"
end

function modifier_creature_corruption:IsPurgable()          
    return false 
end

function modifier_creature_corruption:IsPermanent()         
    return false 
end

function modifier_creature_corruption:IsHidden()         
    return true
end

function modifier_creature_corruption:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
    if not IsServer() then return end
    self.cast_pfx = ParticleManager:CreateParticle("particles/modifiers/creature_corruption.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(self.cast_pfx, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl( self.cast_pfx, 2, Vector( self:GetParent():GetModelRadius()*0.5, 1, 1 ) )
end

function modifier_creature_corruption:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_corruption:AddCustomTransmitterData( )
    return
    {
        radius = self.radius
    }
end

function modifier_creature_corruption:HandleCustomTransmitterData( data )
    self.radius = data.radius
end

function modifier_creature_corruption:OnDestroy()
    if not IsServer() then return end
    if not self.cast_pfx then return end
    ParticleManager:DestroyParticle(self.cast_pfx, true)
    ParticleManager:ReleaseParticleIndex(self.cast_pfx)
end


function modifier_creature_corruption:IsAura()                      return true end
function modifier_creature_corruption:IsAuraActiveOnDeath()         return false end

function modifier_creature_corruption:GetAuraRadius()               return self.radius or 800 end
function modifier_creature_corruption:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_creature_corruption:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_creature_corruption:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_creature_corruption:GetModifierAura()             return "modifier_creature_corruption_debuff" end


function modifier_creature_corruption_debuff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_creature_corruption_debuff:OnCreated(table)
    if not IsServer() then return end
    self.armor = self:GetAbility():GetSpecialValueFor("armor_reduction")
    self.magic_res = self:GetAbility():GetSpecialValueFor("magic_resist_reduction")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_corruption_debuff:OnRefresh()
    if not IsServer() then return end
    self.armor = self:GetAbility():GetSpecialValueFor("armor_reduction")
    self.magic_res = self:GetAbility():GetSpecialValueFor("magic_resist_reduction")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_corruption_debuff:AddCustomTransmitterData( )
    return
    {
        armor = self.armor,
        magic_res = self.magic_res,
    }
end

function modifier_creature_corruption_debuff:HandleCustomTransmitterData( data )
    self.armor = data.armor
    self.magic_res = data.magic_res
end

function modifier_creature_corruption_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
    }
end

function modifier_creature_corruption_debuff:GetModifierPhysicalArmorBonus()
    return -self.armor
end

function modifier_creature_corruption_debuff:GetModifierMagicalResistanceBonus()
    return -self.magic_res
end

function modifier_creature_corruption_debuff:GetTexture()
    return "creature_corruption"
end