
creature_frenzy = class({})

function creature_frenzy:GetIntrinsicModifierName()
    return "modifier_creature_frenzy"
end

modifier_creature_frenzy = class({})

function modifier_creature_frenzy:IsPurgable()          
    return false 
end

function modifier_creature_frenzy:IsPermanent()         
    return false 
end

function modifier_creature_frenzy:IsHidden()         
    return true
end

function modifier_creature_frenzy:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius") 
    self:SetHasCustomTransmitterData(true)
    local rad = self:GetParent():GetModelRadius()
    self.pfx = ParticleManager:CreateParticle( "particles/modifiers/creature_frenzy.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
    ParticleManager:SetParticleControl( self.pfx, 4, Vector( rad*0.75, 1, 1 ) )
    self:AddParticle(self.pfx, false, false, -1, false, false)
end

function modifier_creature_frenzy:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius") 
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_frenzy:AddCustomTransmitterData( )
    return
    {
        radius = self.radius
    }
end

function modifier_creature_frenzy:HandleCustomTransmitterData( data )
    self.radius = data.radius
end

function modifier_creature_frenzy:OnDestroy()
    if not IsServer() then return end
    if not self.pfx then return end
    ParticleManager:DestroyParticle(self.pfx, true)
    ParticleManager:ReleaseParticleIndex(self.pfx)
end


function modifier_creature_frenzy:IsAura()                      return true end
function modifier_creature_frenzy:IsAuraActiveOnDeath()         return false end

function modifier_creature_frenzy:GetAuraRadius()               return self.radius or 800 end
function modifier_creature_frenzy:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_creature_frenzy:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_creature_frenzy:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_creature_frenzy:GetModifierAura()             return "modifier_creature_frenzy_buff" end



modifier_creature_frenzy_buff = class({})

function modifier_creature_frenzy_buff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_creature_frenzy_buff:OnCreated()
    if not IsServer() then return end
    self.ability = self:GetAbility()
    self.attack_speed = self.ability:GetSpecialValueFor("bonus_attack_speed")
    self.move_speed = self.ability:GetSpecialValueFor("bonus_move_speed_pct")
    self.aura_lifesteal  = self.ability:GetSpecialValueFor("bonus_lifesteal")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_frenzy_buff:OnRefresh()
    if not IsServer() then return end
    self.attack_speed = self.ability:GetSpecialValueFor("bonus_attack_speed")
    self.move_speed = self.ability:GetSpecialValueFor("bonus_move_speed_pct")
    self.aura_lifesteal  = self.ability:GetSpecialValueFor("bonus_lifesteal")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_frenzy_buff:AddCustomTransmitterData( )
    return
    {
        attack_speed = self.attack_speed,
        move_speed = self.move_speed,
        aura_lifesteal = self.aura_lifesteal,
    }
end

function modifier_creature_frenzy_buff:HandleCustomTransmitterData( data )
    self.attack_speed = data.attack_speed
    self.move_speed = data.move_speed
    self.aura_lifesteal = data.aura_lifesteal
end


function modifier_creature_frenzy_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,

        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_EVENT_ON_TAKEDAMAGE,

        MODIFIER_PROPERTY_TOOLTIP,
    }
end

function modifier_creature_frenzy_buff:OnTooltip()
    return self.aura_lifesteal
end

function modifier_creature_frenzy_buff:GetModifierAttackSpeedBonus_Constant()
    return self.attack_speed
end

function modifier_creature_frenzy_buff:GetModifierMoveSpeedBonus_Percentage()
    return self.move_speed
end

function modifier_creature_frenzy_buff:GetModifierProcAttack_Feedback( params )
    if IsServer() then
        local pass = false
        if params.target:GetTeamNumber()~=self:GetParent():GetTeamNumber() then
            if (not params.target:IsBuilding()) and (not params.target:IsOther()) then
                pass = true
            end
        end

        if pass then
            self.attack_record = params.record
        end
    end
end


function modifier_creature_frenzy_buff:OnTakeDamage( params )
    if IsServer() then
        local hAttacker = params.attacker
        local hTarget = params.unit
        local flDamage = params.damage

        if hAttacker ~= self:GetParent() or hTarget == nil or hAttacker == hTarget then
            return 0
        end

        if not (self.attack_record and params.record == self.attack_record) then
            return 0
        end

        self.attack_record = nil

        local hModifiers = hAttacker:FindAllModifiers()
        local BonusMult = 0
        local MalusMult = 0
        if #hModifiers > 0 then
            for _, hModifier in pairs(hModifiers) do
                if hModifier:HasFunction(MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE) and not hModifier:HasFunction(MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET) and not hModifier:HasFunction(MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_SOURCE) then
                    local amp_value = 0
                    if hModifier.GetModifierLifestealRegenAmplify_Percentage then
                        amp_value = hModifier:GetModifierLifestealRegenAmplify_Percentage()
                    else
                        amp_value = IsVanillaLifestealAmp(hModifier:GetName())
                    end
                    if amp_value ~= 0 then
                        if amp_value > 0 then
                            BonusMult = BonusMult + ( (100 - BonusMult) * amp_value/100 ) 
                        else
                            MalusMult = MalusMult + ( (100 + MalusMult) * amp_value/100 ) 
                        end
                    end
                end
            end
        end
        
        local flHeal = flDamage * self.aura_lifesteal/100
        flHeal = flHeal + (flHeal * (BonusMult+MalusMult)/100)
        hAttacker:Heal(flHeal, self.ability)

        ParticleManager:ReleaseParticleIndex( ParticleManager:CreateParticle( "particles/generic_gameplay/generic_lifesteal_lanecreeps.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker ) )
    end
end

function modifier_creature_frenzy_buff:GetTexture()
    return "creature_frenzy"
end