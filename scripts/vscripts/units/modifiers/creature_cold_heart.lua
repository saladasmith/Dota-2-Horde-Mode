creature_cold_heart = creature_cold_heart or class({})
modifier_creature_cold_heart = modifier_creature_cold_heart or class({})
modifier_creature_cold_heart_debuff = modifier_creature_cold_heart_debuff or class({})
-------------------------------------------------------------------------------------------------------------------------

function creature_cold_heart:Precache( context )
    PrecacheResource("particle", "particles/generic_gameplay/generic_frozen.vpcf", context )
    PrecacheResource("particle", "particles/modifiers/creature_cold_heart_status.vpcf", context)
    PrecacheResource("particle", "particles/generic_gameplay/generic_slowed_cold.vpcf", context )
    PrecacheResource("particle", "particles/modifiers/creature_cold_heart_deflect.vpcf", context )
    PrecacheResource("particle", "particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_n_cowlofice.vpcf", context )
    PrecacheResource("particle", "particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_p_cowlofice.vpcf", context )
    PrecacheResource("particle", "particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_flash_g_cowlofice.vpcf", context )
end

--------------------------------------------------------------------------------

function creature_cold_heart:GetIntrinsicModifierName()
    return "modifier_creature_cold_heart"
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:IsPurgable()          
    return false 
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:OnCreated()
    if IsServer() then
        local hAbility = self:GetAbility()

        self.flDuration = hAbility:GetSpecialValueFor("frozen_duration")
        self.nMinValue = hAbility:GetSpecialValueFor("shield_min_value")
        self.nShieldPct = math.max(self.nMinValue, self:GetParent():GetMaxHealth() * hAbility:GetSpecialValueFor("shield_pct") / 100)
        self.nRadius = hAbility:GetSpecialValueFor("explosion_radius")
        self.nChance = hAbility:GetSpecialValueFor("on_hit_chance")
        self.nTriggerValue = hAbility:GetSpecialValueFor("on_hit_duration")

        self:SetHasCustomTransmitterData(true)
        self:StartIntervalThink(4)
    end
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:OnRefresh()
    if IsServer() then
        local hAbility = self:GetAbility()

        self.flDuration = hAbility:GetSpecialValueFor("frozen_duration")
        self.nMinValue = hAbility:GetSpecialValueFor("shield_min_value")
        self.nShieldPct = math.max(self.nMinValue, self:GetParent():GetMaxHealth() * hAbility:GetSpecialValueFor("shield_pct") / 100)
        self.nRadius = hAbility:GetSpecialValueFor("explosion_radius")
        self.nChance = hAbility:GetSpecialValueFor("on_hit_chance")
        self.nTriggerValue = hAbility:GetSpecialValueFor("on_hit_duration")

        self:SendBuffRefreshToClients()
    end
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:AddCustomTransmitterData( )
    return
    {
        flDuration = self.flDuration,
        nShieldPct = self.nShieldPct
    }
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:HandleCustomTransmitterData( data )
    self.flDuration = data.flDuration
    self.nShieldPct = data.nShieldPct
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:GetStatusEffectName()
    return "particles/modifiers/creature_cold_heart_status.vpcf"
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:GetEffectName()
    return "particles/generic_gameplay/generic_slowed_cold.vpcf"
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:StatusEffectPriority()
    return 10010
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:OnAttackLanded(params)
    if IsServer() then
        local hTarget = params.target

        if hTarget and hTarget == self:GetParent() and RollPseudoRandom(self.nChance, self:GetAbility()) then
            self:IceExplosion(true)
        end
    end
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:GetModifierIncomingPhysicalDamageConstant( params )
    if IsServer() then
        local hParent = self:GetParent()
        local hAbility = self:GetAbility()
        local flDamage = params.damage

        if flDamage > self.nShieldPct then
            self:IceExplosion()
            self:Destroy()

            return -self.nShieldPct
        else
            local nRadius = hParent:GetModelRadius()

            EmitSoundOn("ColdHeart.Deflect", hParent)
            local nDeflectFX = ParticleManager:CreateParticle("particles/modifiers/creature_cold_heart_deflect.vpcf", PATTACH_POINT_FOLLOW, hParent)
            ParticleManager:SetParticleControlEnt(nDeflectFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
            ParticleManager:SetParticleControl(nDeflectFX, 1, Vector(nRadius, nRadius, nRadius))
            ParticleManager:ReleaseParticleIndex(nDeflectFX)

            self.nShieldPct = self.nShieldPct - flDamage
            self:SendBuffRefreshToClients()
            return -flDamage
        end
    else
        return self.nShieldPct
    end
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:IceExplosion(bOnHit)
    local hParent = self:GetParent()
    local hAbility = self:GetAbility()
    local flDuration = self.flDuration

    if bOnHit then
        flDuration = flDuration * self.nTriggerValue / 100
    end

    EmitSoundOn("ColdHeart.Explode", hParent)
    ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_n_cowlofice.vpcf", PATTACH_ABSORIGIN, hParent))
    ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_p_cowlofice.vpcf", PATTACH_ABSORIGIN, hParent))
    ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/crystal_maiden/crystal_maiden_cowl_of_ice/maiden_crystal_nova_flash_g_cowlofice.vpcf", PATTACH_ABSORIGIN, hParent))

    local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
    for _, hEnemy in pairs(hEnemies) do
        hEnemy:AddNewModifier(hParent, hAbility, "modifier_creature_cold_heart_debuff", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
    end
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart:GetTexture()
    return "creature_cold_heart"
end

---------------------------------------------------------------------------------------------------------

function modifier_creature_cold_heart_debuff:OnCreated()
    if IsServer() then
        EmitSoundOn("ColdHeart.Freeze", self:GetParent())
    end
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart_debuff:CheckState()
    local vState = {
        [MODIFIER_STATE_FROZEN] = true,
        [MODIFIER_STATE_STUNNED] = true,
    }

    return vState
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart_debuff:GetEffectName()
    return "particles/generic_gameplay/generic_frozen.vpcf"
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart_debuff:StatusEffectPriority()
    return 10
end

--------------------------------------------------------------------------------

function modifier_creature_cold_heart_debuff:GetTexture()
    return "creature_cold_heart"
end