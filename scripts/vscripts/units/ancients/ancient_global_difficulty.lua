
ancient_global_difficulty = class({})
modifier_ancient_global_difficulty_creep_buff = class({})
modifier_ancient_global_difficulty_tower_buff = class({})
modifier_ancient_global_difficulty_boss_buff = class({})

difficulty_icon = {}
difficulty_icon[0] = ""
difficulty_icon[1] = "medium_difficulty"
difficulty_icon[2] = "hard_difficulty"
difficulty_icon[3] = "ultra_difficulty"

function ancient_global_difficulty:GetAbilityTextureName()
    return difficulty_icon[self:GetLevel()]
end

function ancient_global_difficulty:IsHidden()
        if self:GetAbility() then        
        return self:GetAbility():GetLevel() < 1
    end
    return false
end

function ancient_global_difficulty:Spawn()
    if IsServer() then
        ListenToGameEvent("npc_spawned", Dynamic_Wrap(ancient_global_difficulty, "OnNPCSpawned"), self)

        local hCaster = self:GetCaster()
        local hUnits = FindUnitsInRadius( hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false )
        for _, hUnit in pairs(hUnits) do
            if hUnit:IsTower() then
                hUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_difficulty_tower_buff", { duration = -1 } )
            end
        end
    end
end

function ancient_global_difficulty:OnNPCSpawned(event)
    local spawnedUnit = EntIndexToHScript( event.entindex )
    local hCaster = self:GetCaster()

    if not spawnedUnit or spawnedUnit:GetClassname() == "npc_dota_thinker" or spawnedUnit:IsPhantom() then
        return
    end

    if hCaster:GetTeamNumber() == spawnedUnit:GetTeamNumber() then
        return
    end

    if spawnedUnit:IsConsideredHero() then
        spawnedUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_difficulty_boss_buff", { duration = -1 } )
    else
        spawnedUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_difficulty_creep_buff", { duration = -1 } )
    end
end    

-----------------------------------------------------------------------------------------------------------------------------
function modifier_ancient_global_difficulty_creep_buff:IsDebuff()           return false end
function modifier_ancient_global_difficulty_creep_buff:IsPurgable()         return false end
function modifier_ancient_global_difficulty_creep_buff:IsPurgeException()   return false end

function modifier_ancient_global_difficulty_creep_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ancient_global_difficulty_creep_buff:GetModifierTotalDamageOutgoing_Percentage( params )
    return self:GetAbility():GetSpecialValueFor("damage_increase_pct")
end

function modifier_ancient_global_difficulty_creep_buff:GetModifierIncomingDamage_Percentage( params )
    return self:GetAbility():GetSpecialValueFor("damage_decrease_pct")
end

function modifier_ancient_global_difficulty_creep_buff:GetModifierPreAttack_BonusDamage( params )
    return self:GetAbility():GetSpecialValueFor("bonus_damage_creep")
end

function modifier_ancient_global_difficulty_creep_buff:GetModifierAttackSpeedBonus_Constant( params )
    return self:GetAbility():GetSpecialValueFor("bonus_attack_speed_creep")
end

function modifier_ancient_global_difficulty_creep_buff:GetModifierPhysicalArmorBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_armor_creep")
end

function modifier_ancient_global_difficulty_creep_buff:GetModifierMagicalResistanceBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_resist_creep")   
end


function modifier_ancient_global_difficulty_creep_buff:GetTexture()
    return difficulty_icon[self:GetAbility():GetLevel()]
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_difficulty_tower_buff:IsDebuff()           return false end
function modifier_ancient_global_difficulty_tower_buff:IsPurgable()         return false end
function modifier_ancient_global_difficulty_tower_buff:IsPurgeException()   return false end

function modifier_ancient_global_difficulty_tower_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end


function modifier_ancient_global_difficulty_tower_buff:GetModifierTotalDamageOutgoing_Percentage( params )
    return self:GetAbility():GetSpecialValueFor("damage_increase_pct")
end

function modifier_ancient_global_difficulty_tower_buff:GetModifierIncomingDamage_Percentage( params )
    return self:GetAbility():GetSpecialValueFor("damage_decrease_pct")
end

function modifier_ancient_global_difficulty_tower_buff:GetModifierPhysicalArmorBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_armor_building")
end

function modifier_ancient_global_difficulty_tower_buff:GetModifierMagicalResistanceBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_resist_building")
end

function modifier_ancient_global_difficulty_tower_buff:GetTexture()
    return difficulty_icon[self:GetAbility():GetLevel()]
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_difficulty_boss_buff:IsDebuff()           return false end
function modifier_ancient_global_difficulty_boss_buff:IsPurgable()         return false end
function modifier_ancient_global_difficulty_boss_buff:IsPurgeException()   return false end

function modifier_ancient_global_difficulty_boss_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
    }
end

function modifier_ancient_global_difficulty_boss_buff:GetModifierTotalDamageOutgoing_Percentage( params )
    return self:GetAbility():GetSpecialValueFor("damage_increase_pct")
end

function modifier_ancient_global_difficulty_boss_buff:GetModifierIncomingDamage_Percentage( params )
    return self:GetAbility():GetSpecialValueFor("damage_decrease_pct")
end

function modifier_ancient_global_difficulty_boss_buff:GetTexture()
    if self:GetAbility() then
        return difficulty_icon[self:GetAbility():GetLevel()]
    end
    return "medium_difficulty"
end
