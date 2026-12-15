tower_effect_aura = class({})
modifier_tower_effect_aura_buff_emitter = class({})
modifier_tower_effect_aura_buff = class({})
modifier_tower_effect_aura_debuff = class({})

function tower_effect_aura:GetIntrinsicModifierName()
    return "modifier_tower_effect_aura_buff_emitter"
end


function modifier_tower_effect_aura_buff_emitter:IsHidden()	return true end

function modifier_tower_effect_aura_buff_emitter:OnCreated()
    if not self:GetAbility() then return end
    self.sModifierName = "modifier_tower_effect_aura_buff"
end

function modifier_tower_effect_aura_buff_emitter:IsAura()                      
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("aura_radius") > 0 
    end
    return false
end

function modifier_tower_effect_aura_buff_emitter:GetAuraRadius()               
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("aura_radius")
    end
    return 0
end

function modifier_tower_effect_aura_buff_emitter:IsAuraActiveOnDeath()         return false end
function modifier_tower_effect_aura_buff_emitter:GetAuraDuration()             return 1 end
function modifier_tower_effect_aura_buff_emitter:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_tower_effect_aura_buff_emitter:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_tower_effect_aura_buff_emitter:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING end
function modifier_tower_effect_aura_buff_emitter:GetModifierAura()             return self.sModifierName end

function modifier_tower_effect_aura_buff_emitter:GetAuraEntityReject(hEntity)
    if hEntity:GetTeamNumber() == self:GetParent():GetTeamNumber() then
        self.sModifierName = "modifier_tower_effect_aura_buff"
    else
        self.sModifierName = "modifier_tower_effect_aura_debuff"
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_tower_effect_aura_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_tower_effect_aura_buff:OnTooltip()
    return self:GetAbility():GetSpecialValueFor("truestrike")
end

function modifier_tower_effect_aura_buff:GetModifierProcAttack_Feedback( params )
    if IsServer() then
        if RollPseudoRandom(self:GetAbility():GetSpecialValueFor("truestrike"), self) then
            self.pierce = true
        else
            self.pierce = false
        end
    end
end

function modifier_tower_effect_aura_buff:CheckState()
    local state = {}
    
    if self.pierce == true then
        state[MODIFIER_STATE_CANNOT_MISS] = true
    end

    return state
end

function modifier_tower_effect_aura_buff:GetTexture()
    return "tower_effect_aura_buff"
end

-----------------------------------------------------------------------------------------------------------------------------

-----------------------------------------------------------------------------------------------------------------------------

function modifier_tower_effect_aura_debuff:IsDebuff()       return true end
function modifier_tower_effect_aura_debuff:IsPurgable()     return true end

function modifier_tower_effect_aura_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_tower_effect_aura_debuff:GetModifierMagicalResistanceBonus()
    return self:GetAbility():GetSpecialValueFor("magic_resistance")
end

function modifier_tower_effect_aura_debuff:GetModifierPhysicalArmorBonus()
    return self:GetAbility():GetSpecialValueFor("armor")
end

function modifier_tower_effect_aura_debuff:GetTexture()
    return "tower_effect_aura_debuff"
end