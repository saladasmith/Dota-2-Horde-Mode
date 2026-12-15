-- Created by Elfansoer
--------------------------------------------------------------------------------
local tempTable = require("util/tempTable")
modifier_huskar_life_break_lua_22 = class({})

function modifier_huskar_life_break_lua_22:IsPurgable()     return false end
--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:OnCreated( kv )
    local hParent = self:GetParent()
    local hAbility = self:GetAbility()
    self.speed = hAbility:GetSpecialValueFor( "charge_speed" )
    self.max_damage = hAbility:GetSpecialValueFor( "max_damage" )
    self.damage_pct = hAbility:GetSpecialValueFor( "health_damage" )
    self.cost_pct = hAbility:GetSpecialValueFor( "health_cost_percent" )
    self.flTauntDuration = hAbility:GetSpecialValueFor( "taunt_duration" )

    self.close_distance = 80
    self.far_distance = 1450

    if IsServer() then
        hParent:StartGesture(ACT_DOTA_CAST_LIFE_BREAK_START)

        self.target = tempTable:RetATValue( kv.target )

        hParent:Purge( false, true, false, false, false )

        if self:ApplyHorizontalMotionController() == false then
            self:Destroy()
        end
    end
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:OnDestroy()
    if IsServer() then
        local hParent = self:GetParent()
        local hCaster = self:GetCaster()
        local hAbility = self:GetAbility()
        local flDuration = hAbility:GetSpecialValueFor("slow_duration_tooltip")

        hParent:RemoveGesture(ACT_DOTA_CAST_LIFE_BREAK_START)
        hParent:StartGesture(ACT_DOTA_CAST_LIFE_BREAK_END)

        hParent:InterruptMotionControllers( true )

        if not self.success then return end

        if not self.target or self.target:IsNull() or not IsValidEntity(self.target) or not self.target:IsAlive() then
            return 0
        end

        local nFinalDamage = math.min(self.damage_pct * self.target:GetHealth(), self.max_damage)

        local damageTable = {
            victim = self.target,
            attacker = hCaster,
            damage = nFinalDamage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = hAbility
        }

        ApplyDamage(damageTable)

        self.target:AddNewModifier(hCaster, hAbility, "modifier_huskar_life_break_lua_debuff", {duration = flDuration * (1 - self.target:GetStatusResistance())})
        
        if hAbility:GetSpecialValueFor("life_break_heal_radius") > 0 then
            local nHealValue = damageTable.damage
            local hAllies = FindUnitsInRadius(hCaster:GetTeam(), self.target:GetOrigin(), nil, hAbility:GetSpecialValueFor("life_break_heal_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)

            for _, hAlly in pairs(hAllies) do
                if hAlly ~= hCaster then
                    hAlly:HealWithParams(nHealValue, hAbility, false, true, hCaster, false)
                    SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, hAlly, nHealValue, hCaster)
                end
            end

            local nHealFX = ParticleManager:CreateParticle("particles/units/heroes/hero_huskar/huskar_aoe_heal.vpcf", PATTACH_CUSTOMORIGIN, hCaster)
            ParticleManager:SetParticleControl(nHealFX, 0, GetGroundPosition(self.target:GetOrigin(), hCaster))
            ParticleManager:SetParticleControl(nHealFX, 1, Vector(hAbility:GetSpecialValueFor("life_break_heal_radius"), 0, 0))
            ParticleManager:ReleaseParticleIndex(nHealFX)
        elseif hAbility:GetSpecialValueFor("splash_radius") > 0 then
            local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), self.target:GetOrigin(), nil, hAbility:GetSpecialValueFor("splash_radius"), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

            for _, hEnemy in pairs(hEnemies) do
                if hEnemy ~= self.target then
                    hEnemy:AddNewModifier(hCaster, hAbility, "modifier_huskar_life_break_lua_debuff", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})

                    local nCastFX = ParticleManager:CreateParticle(hAbility.pCast, PATTACH_ABSORIGIN_FOLLOW, hCaster)
                    ParticleManager:SetParticleControlEnt(nCastFX, 1, hCaster, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
                    ParticleManager:SetParticleControlEnt(nCastFX, 2, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
                    ParticleManager:ReleaseParticleIndex(nCastFX)

                    local nLifebreakFX = ParticleManager:CreateParticle(hAbility.pLifebreak, PATTACH_CUSTOMORIGIN, hCaster)
                    ParticleManager:SetParticleControlEnt(nLifebreakFX, 0, hEnemy, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
                    ParticleManager:SetParticleControl(nLifebreakFX, 1, hEnemy:GetOrigin())
                    ParticleManager:ReleaseParticleIndex(nLifebreakFX)
                end
            end
        end

        if hCaster:HasScepter() then
            self.target:AddNewModifier(hCaster, hAbility, "modifier_huskar_life_break_lua_taunt", {duration = self.flTauntDuration * (1 - self.target:GetStatusResistance())})
        end

        local nCastFX = ParticleManager:CreateParticle(hAbility.pCast, PATTACH_ABSORIGIN_FOLLOW, hCaster)
        ParticleManager:SetParticleControlEnt(nCastFX, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
        ParticleManager:SetParticleControlEnt(nCastFX, 2, self.target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
        ParticleManager:ReleaseParticleIndex(nCastFX)

        local nLifebreakFX = ParticleManager:CreateParticle(hAbility.pLifebreak, PATTACH_CUSTOMORIGIN, hCaster)
        ParticleManager:SetParticleControlEnt(nLifebreakFX, 0, self.target, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0, 0, 0), true)
        ParticleManager:SetParticleControl(nLifebreakFX, 1, self.target:GetOrigin())
        ParticleManager:ReleaseParticleIndex(nLifebreakFX)
        EmitSoundOn( "Hero_Huskar.Life_Break.Impact", self.target )
    end
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:CheckState()
    return {
        [MODIFIER_STATE_DEBUFF_IMMUNE] = true,
        [MODIFIER_STATE_DISARMED] = true,
    }
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:DeclareFunctions()
    return {MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS}
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:GetModifierMagicalResistanceBonus()
    return 60
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:UpdateHorizontalMotion( me, dt )
    local origin = self:GetParent():GetOrigin()

    if not self.target or self.target:IsNull() or not IsValidEntity(self.target) then
        self:EndCharge( false )
        return 0
    end

    if not self.target:IsAlive() then
        self:EndCharge( false )
    end

    -- get direction
    local direction = self.target:GetOrigin() - origin
    direction.z = 0
    local distance = direction:Length2D()
    direction = direction:Normalized()

    -- stop if close to target
    if distance<self.close_distance then
        self:EndCharge( true )
    elseif distance>self.far_distance then
        self:EndCharge( false )
    end

    -- move towards direction
    local target = origin + direction * self.speed * dt
    self:GetParent():SetOrigin( target )

    -- face towards target
    self:GetParent():FaceTowards( self.target:GetOrigin() )
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:OnHorizontalMotionInterrupted()
    self:Destroy()
end

--------------------------------------------------------------------------------

function modifier_huskar_life_break_lua_22:EndCharge( success )
    if not self.target or self.target:IsNull() or not IsValidEntity(self.target) then
        self:Destroy()
        return
    end

    if success and (not self.target:TriggerSpellAbsorb(self:GetAbility())) then
        self.success = true
    end

    self:Destroy()
end