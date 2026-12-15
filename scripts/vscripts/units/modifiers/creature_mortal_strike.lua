creature_mortal_strike = creature_mortal_strike or class({})
modifier_creature_mortal_strike = modifier_creature_mortal_strike or class({})

function creature_mortal_strike:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_spectre/spectre_desolate_debuff.vpcf", context )
end

function creature_mortal_strike:GetIntrinsicModifierName()
    return "modifier_creature_mortal_strike"
end

function modifier_creature_mortal_strike:IsPurgable()          
    return false 
end

function modifier_creature_mortal_strike:IsHidden()         
    return false
end

function modifier_creature_mortal_strike:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.parent = self:GetParent()
    self.ability = self:GetAbility()
    self.bonus_damage_pct = self.ability:GetSpecialValueFor("bonus_damage_pct")
    self.crit_chance = self.ability:GetSpecialValueFor("crit_chance")
    self.crit_multiplier = self.ability:GetSpecialValueFor("crit_multiplier")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_mortal_strike:OnRefresh()
    if not IsServer() then return end
    self.parent = self:GetParent()
    self.bonus_damage_pct = self.ability:GetSpecialValueFor("bonus_damage_pct")
    self.crit_chance = self.ability:GetSpecialValueFor("crit_chance")
    self.crit_multiplier = self.ability:GetSpecialValueFor("crit_multiplier")
    self:SetHasCustomTransmitterData(true)
end

function modifier_creature_mortal_strike:AddCustomTransmitterData( )
    return
    {
        bonus_damage_pct = self.bonus_damage_pct,
        crit_chance = self.crit_chance,
        crit_multiplier = self.crit_multiplier
    }
end

function modifier_creature_mortal_strike:HandleCustomTransmitterData( data )
    self.bonus_damage_pct = data.bonus_damage_pct
    self.crit_chance = data.crit_chance
    self.crit_multiplier = data.crit_multiplier
end


function modifier_creature_mortal_strike:GetEffectName()
    return "particles/units/heroes/hero_spectre/spectre_desolate_debuff.vpcf"
end


function modifier_creature_mortal_strike:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_BASEDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK
    }

    return funcs
end

function modifier_creature_mortal_strike:GetModifierBaseDamageOutgoing_Percentage()
    return self.bonus_damage_pct
end

function modifier_creature_mortal_strike:GetModifierPreAttack_CriticalStrike( params )
    if IsServer() then
        if RollPseudoRandom(self.crit_chance, self) then
            self.attack_record = params.record
            return self.crit_multiplier
        end
    end
    return 0
end
function modifier_creature_mortal_strike:GetModifierProcAttack_Feedback( params )
    if IsServer() then
        if self.attack_record and params.record == self.attack_record then
            self.attack_record = nil
            EmitSoundOn("DOTA_Item.Daedelus.Crit", params.target)
        end
    end
end

function modifier_creature_mortal_strike:GetTexture()
    return "creature_mortal_strike"
end