modifier_give_vision = class({})

ancient_global_defense = class({})
modifier_ancient_global_defense_creep_buff = class({})
modifier_ancient_global_defense_tower_buff = class({})
modifier_ancient_global_defense_normal_buff = class({})

function ancient_global_defense:Spawn()
    if IsServer() then
        ListenToGameEvent("npc_spawned", Dynamic_Wrap(ancient_global_defense, "OnNPCSpawned"), self)
        local hCaster = self:GetCaster()
        local hUnits = FindUnitsInRadius( hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false )
		hCaster:AddNewModifier(hCaster, nil, "modifier_give_vision", {duration = 0.5})
        for _, hUnit in pairs(hUnits) do
            if hUnit:IsTower() then
                hUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_defense_tower_buff", { duration = -1 } )
            elseif hUnit:IsHero() or hUnit:IsConsideredHero() then
                hUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_defense_normal_buff", { duration = -1 } )
            end
        end
    end
end

function ancient_global_defense:OnNPCSpawned(event)
    local spawnedUnit = EntIndexToHScript( event.entindex )
    local hCaster = self:GetCaster()

    if not spawnedUnit or spawnedUnit:GetClassname() == "npc_dota_thinker" or spawnedUnit:IsPhantom() then
        return
    end

    if hCaster:GetTeamNumber() ~= spawnedUnit:GetTeamNumber() then
        return
    end

    if spawnedUnit:IsConsideredHero() then
        spawnedUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_defense_normal_buff", { duration = -1 } )
    else
        spawnedUnit:AddNewModifier( hCaster, self, "modifier_ancient_global_defense_creep_buff", { duration = -1 } )
    end
end

-----------------------------------------------------------------------------------------------------------------------------


function modifier_ancient_global_defense_creep_buff:IsDebuff()              return false end
function modifier_ancient_global_defense_creep_buff:IsPurgable()            return false end
function modifier_ancient_global_defense_creep_buff:IsPurgeException()      return false end
function modifier_ancient_global_defense_creep_buff:IsHidden()
    if self:GetAbility() then        
        return self:GetAbility():GetLevel() < 1
    end
    return false
end

function modifier_ancient_global_defense_creep_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ancient_global_defense_creep_buff:GetModifierPhysicalArmorBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_armor_creep")
end

function modifier_ancient_global_defense_creep_buff:GetModifierMagicalResistanceBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_resist_creep")
end

function modifier_ancient_global_defense_creep_buff:GetTexture()
    return "global_armor_buff"
end


-----------------------------------------------------------------------------------------------------------------------------
function modifier_ancient_global_defense_tower_buff:IsDebuff()              return false end
function modifier_ancient_global_defense_tower_buff:IsPurgable()            return false end
function modifier_ancient_global_defense_tower_buff:IsPurgeException()      return false end
function modifier_ancient_global_defense_tower_buff:IsHidden()
    if self:GetAbility() then        
        return self:GetAbility():GetLevel() < 1
    end
    return false
end

function modifier_ancient_global_defense_tower_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ancient_global_defense_tower_buff:GetModifierPhysicalArmorBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_armor_tower")
end

function modifier_ancient_global_defense_tower_buff:GetModifierMagicalResistanceBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_resist_tower")
end

function modifier_ancient_global_defense_tower_buff:GetTexture()
    return "global_armor_buff"
end

-----------------------------------------------------------------------------------------------------------------------------

function modifier_ancient_global_defense_normal_buff:IsDebuff()              return false end
function modifier_ancient_global_defense_normal_buff:IsPurgable()            return false end
function modifier_ancient_global_defense_normal_buff:IsPurgeException()      return false end
function modifier_ancient_global_defense_normal_buff:IsHidden()
    if self:GetAbility() then        
        return self:GetAbility():GetLevel() < 1
    end
    return false
end

function modifier_ancient_global_defense_normal_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ancient_global_defense_normal_buff:GetModifierPhysicalArmorBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_armor")
end

function modifier_ancient_global_defense_normal_buff:GetModifierMagicalResistanceBonus( params )
    return self:GetAbility():GetSpecialValueFor("bonus_resist")
end

function modifier_ancient_global_defense_normal_buff:GetTexture()
    return "global_armor_buff"
end


function modifier_give_vision:IsDebuff()                        return false end
function modifier_give_vision:IsHidden()                        return true end
function modifier_give_vision:IsPurgable()                      return false end
function modifier_give_vision:IsPurgeException()                return false end
function modifier_give_vision:DeclareFunctions()                return {MODIFIER_PROPERTY_PROVIDES_FOW_POSITION} end
function modifier_give_vision:GetModifierProvidesFOWVision()    return 1 end