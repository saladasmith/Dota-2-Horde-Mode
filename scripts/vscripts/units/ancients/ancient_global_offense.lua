ancient_global_offense = class({})
modifier_ancient_global_offense_buff = class({})

function ancient_global_offense:Spawn()
    if IsServer() then
        ListenToGameEvent("npc_spawned", Dynamic_Wrap(ancient_global_offense, "OnNPCSpawned"), self)
        local hCaster = self:GetCaster()
        local hUnits = FindUnitsInRadius( hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false )
        hCaster:AddNewModifier(hCaster, nil, "modifier_give_vision", {duration = 0.5})
        for _, hUnit in pairs(hUnits) do
            hUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_offense_buff", { duration = -1 } )
        end
    end
end

function ancient_global_offense:OnNPCSpawned(event)
    local spawnedUnit = EntIndexToHScript( event.entindex )
    local hCaster = self:GetCaster()

    if not spawnedUnit or spawnedUnit:GetClassname() == "npc_dota_thinker" or spawnedUnit:IsPhantom() then
        return
    end

    if hCaster:GetTeamNumber() ~= spawnedUnit:GetTeamNumber() then
        return
    end

    spawnedUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_offense_buff", { duration = -1 } )
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_offense_buff:IsDebuff()              return false end
function modifier_ancient_global_offense_buff:IsPurgable()            return false end
function modifier_ancient_global_offense_buff:IsPurgeException()      return false end
function modifier_ancient_global_offense_buff:IsHidden()
    if self:GetAbility() then        
        return self:GetAbility():GetLevel() < 1
    end
    return false
end

function modifier_ancient_global_offense_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_ancient_global_offense_buff:GetModifierPreAttack_BonusDamage( params )
    return self:GetAbility():GetSpecialValueFor("bonus_damage")
end

function modifier_ancient_global_offense_buff:GetModifierAttackSpeedBonus_Constant( params )
    return self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
end

function modifier_ancient_global_offense_buff:GetTexture()
    return "global_buff"
end

